# Министерство науки и высшего образования Российской Федерации

**ФЕДЕРАЛЬНОЕ ГОСУДАРСТВЕННОЕ АВТОНОМНОЕ ОБРАЗОВАТЕЛЬНОЕ УЧРЕЖДЕНИЕ ВЫСШЕГО ОБРАЗОВАНИЯ**

**«НАЦИОНАЛЬНЫЙ ИССЛЕДОВАТЕЛЬСКИЙ УНИВЕРСИТЕТ ИТМО»**  
(Университет ИТМО)

Факультет: Прикладной информатики  
Образовательная программа: Автоматизация разработки и управления информационными системами  
Направление подготовки (специальность): 11.03.02

---

# ПРАКТИЧЕСКАЯ РАБОТА № 4

**По дисциплине:** «Введение в OC Linux»  
**Тема:** Подсистема хранения Linux: диски, файловые системы, LVM  
**Выполнил:** Стрельцова А.П.  
**Проверил:** ____________________  
**Дата:** ____________________

Санкт-Петербург, 2026

---

# Ход работы

## Артефакты выполнения

### Часть 1. Подключение диска и монтирование файловой системы

К виртуальной машине подключён дополнительный диск объёмом 2 ГБ. Сначала определено его имя и проверено, как новое устройство отображается в системе.

#### Определение нового диска

В выводе `lsblk` новый диск определяется как `/dev/sdb`.

```text
sap-1@linux:~$ lsblk
NAME   MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda      8:0    0   20G  0 disk
├─sda1   8:1    0 18,9G  0 part /
├─sda2   8:2    0    1K  0 part
└─sda5   8:5    0  1,1G  0 part [SWAP]
sdb      8:16   0    2G  0 disk
sr0     11:0    1 1024M  1 rom
```

#### Определение размера сектора и количества секторов

Командами `blockdev` получены размер логического сектора и общее количество секторов нового диска. Дополнительно размер устройства проверен через `lsblk`.

```text
sap-1@linux:~$ sudo blockdev --getss /dev/sdb
[sudo] пароль для sap-1:
512
sap-1@linux:~$ sudo blockdev --getsz /dev/sdb
4194304
sap-1@linux:~$ lsblk /dev/sdb -o NAME,SIZE,TYPE
NAME SIZE TYPE
sdb    2G disk
```

#### Проверка свободного места и точки монтирования

Вывод `df -h` показывает смонтированную файловую систему `/dev/sdb1` в каталоге `/mnt/disk1` и доступное на ней пространство.

```text
sap-1@linux:~$ df -h
Файловая система Размер Использовано  Дост Использовано% Cмонтировано в
udev               951M            0  951M            0% /dev
tmpfs              198M         1,3M  197M            1% /run
/dev/sda1           19G         6,8G   11G           39% /
tmpfs              987M          16K  987M            1% /dev/shm
tmpfs              5,0M         8,0K  5,0M            1% /run/lock
tmpfs              1,0M            0  1,0M            0% /run/credentials/systemd-journald.service
tmpfs              987M          16K  987M            1% /tmp
tmpfs              198M          88K  198M            1% /run/user/1000
tmpfs              198M          60K  198M            1% /run/user/1001
/dev/sdb1          974M         280K  906M            1% /mnt/disk1
```

### Часть 2. Получение информации и изменение параметров файловой системы

Корневая файловая система определена командой `findmnt`. С помощью `tune2fs -l` получены её основные параметры: UUID, магическое число, состояние, количество inode и блоков, размер блока, число свободных блоков и inode, время последней записи и счётчик монтирований. Команда `df -i` использована для проверки использования inode.

Для файловой системы нового раздела отдельно проверено количество зарезервированных блоков. Резерв уменьшен с 5 % до 1 % командой `tune2fs -m 1`; вывод до и после изменения приведён ниже.

```text
sap-1@linux:~$ findmnt -no SOURCE /
/dev/sda1
sap-1@linux:~$ sudo tune2fs -l /dev/sda1
tune2fs 1.47.2 (1-Jan-2025)
Filesystem volume name:   <none>
Last mounted on:          /
Filesystem UUID:          4190c182-92e5-431e-a72a-a87dfd2079ac
Filesystem magic number:  0xEF53
Filesystem revision #:    1 (dynamic)
Filesystem features:      has_journal ext_attr resize_inode dir_index orphan_file filetype needs_recovery extent 64bit flex_bg metadata_csum_seed sparse_super large_file huge_file dir_nlink extra_isize metadata_csum orphan_present
Filesystem flags:         signed_directory_hash
Default mount options:    user_xattr acl
Filesystem state:         clean
Errors behavior:          Continue
Filesystem OS type:       Linux
Inode count:              1240320
Block count:              4960256
Reserved block count:     248012
Overhead clusters:        121900
Free blocks:              3073800
Free inodes:              1089345
First block:              0
Block size:               4096
Fragment size:            4096
Group descriptor size:    64
Reserved GDT blocks:      1024
Blocks per group:         32768
Fragments per group:      32768
Inodes per group:         8160
Inode blocks per group:   510
Flex block group size:    16
Filesystem created:       Wed Sep  9 21:54:04 2026
Last mount time:          Mon Dec  7 22:43:57 2026
Last write time:          Mon Dec  7 22:43:55 2026
Mount count:              31
Maximum mount count:      -1
Last checked:             Wed Sep  9 21:54:04 2026
Check interval:           0 (<none>)
Lifetime writes:          13 GB
Reserved blocks uid:      0 (user root)
Reserved blocks gid:      0 (group root)
First inode:              11
Inode size:               256
Required extra isize:     32
Desired extra isize:      32
Journal inode:            8
Default directory hash:   half_md4
Directory Hash Seed:      730f3d5e-8165-40d0-8626-2138a9037462
Journal backup:           inode blocks
Checksum type:            crc32c
Checksum:                 0xd8f02eac
Checksum seed:            0xebaf8803
Orphan file inode:        12
sap-1@linux:~$ df -i /dev/sda1
Файловая система  Iнодов IИспользовано IСвободно IИспользовано% Cмонтировано в
/dev/sda1        1240320        150984   1089336            13% /
sap-1@linux:~$ sudo tune2fs -l /dev/sdb1 | grep -E 'Block count|Reserved block count'
Block count:              262144
Reserved block count:     13107
sap-1@linux:~$ sudo tune2fs -m 1 /dev/sdb1
tune2fs 1.47.2 (1-Jan-2025)
Setting reserved blocks percentage to 1% (2621 blocks)
sap-1@linux:~$ sudo tune2fs -l /dev/sdb1 | grep -E 'Block count|Reserved block count'
Block count:              262144
Reserved block count:     2621
sap-1@linux:~$
```

### Часть 3. Изменение размера раздела и файловой системы

#### Исходный размер раздела

Перед изменением проверена таблица разделов диска `/dev/sdb`. Изначально раздел `/dev/sdb1` занимал около 1 ГБ.

```text
sap-1@linux:~$ sudo fdisk -l /dev/sdb
[sudo] пароль для sap-1:
Диск /dev/sdb: 2 GiB, 2147483648 байт, 4194304 секторов
Disk model: VBOX HARDDISK
Единицы: секторов по 1 * 512 = 512 байт
Размер сектора (логический/физический): 512 байт / 512 байт
Размер I/O (минимальный/оптимальный): 512 байт / 512 байт
Тип метки диска: gpt
Идентификатор диска: 93854583-B7D8-48CF-8DC9-3FFF75706BF8

Устр-во    начало   Конец Секторы Размер Тип
/dev/sdb1    2048 2099199 2097152     1G Файловая система Linux

```

#### Проверка и увеличение файловой системы

После изменения границ раздела файловая система проверена утилитой `e2fsck`. Затем выполнено расширение ext4 командой `resize2fs`.

```text
sap-1@linux:~$ sudo e2fsck -f /dev/sdb1
e2fsck 1.47.2 (1-Jan-2025)
/dev/sdb1: recovering journal
Pass 1: Checking inodes, blocks, and sizes
Pass 2: Checking directory structure
Pass 3: Checking directory connectivity
Pass 4: Checking reference counts
Pass 5: Checking group summary information

/dev/sdb1: ***** FILE SYSTEM WAS MODIFIED *****
/dev/sdb1: 12/65536 files (0.0% non-contiguous), 13019/262144 blocks
sap-1@linux:~$ sudo resize2fs /dev/sdb1
resize2fs 1.47.2 (1-Jan-2025)
Resizing the filesystem on /dev/sdb1 to 523776 (4k) blocks.
The filesystem on /dev/sdb1 is now 523776 (4k) blocks long.


```

#### Проверка нового размера

Повторный вывод `fdisk -l` показывает, что раздел `/dev/sdb1` теперь занимает практически весь диск объёмом 2 ГБ. В выводе `df -h` отображается увеличенный размер файловой системы, смонтированной в `/mnt/disk1`.

```text
sap-1@linux:~$ sudo fdisk -l /dev/sdb
Диск /dev/sdb: 2 GiB, 2147483648 байт, 4194304 секторов
Disk model: VBOX HARDDISK
Единицы: секторов по 1 * 512 = 512 байт
Размер сектора (логический/физический): 512 байт / 512 байт
Размер I/O (минимальный/оптимальный): 512 байт / 512 байт
Тип метки диска: gpt
Идентификатор диска: 93854583-B7D8-48CF-8DC9-3FFF75706BF8

Устр-во    начало   Конец Секторы Размер Тип
/dev/sdb1    2048 4192255 4190208     2G Файловая система Linux
sap-1@linux:~$ sudo df -h
Файловая система Размер Использовано  Дост Использовано% Cмонтировано в
udev               951M            0  951M            0% /dev
tmpfs              198M         1,3M  197M            1% /run
/dev/sda1           19G         6,8G   11G           39% /
tmpfs              987M          16K  987M            1% /dev/shm
tmpfs              5,0M         8,0K  5,0M            1% /run/lock
tmpfs              1,0M            0  1,0M            0% /run/credentials/systemd-journald.service
tmpfs              987M          16K  987M            1% /tmp
tmpfs              198M          92K  198M            1% /run/user/1000
tmpfs              198M          60K  198M            1% /run/user/1001
/dev/sdb1          2,0G         296K  1,9G            1% /mnt/disk1
sap-1@linux:~$
```

### Часть 4. Логические тома LVM

Для работы с LVM подготовлены семь физических томов на разделах дополнительных дисков. На их основе созданы три группы томов с разными типами размещения данных: линейный, чередующийся и зеркальный.

#### Подготовка физических томов

Командой `pvcreate` разделы дополнительных дисков инициализированы как Physical Volume. Результат проверен командой `pvs`.

```text
sap-1@linux:~$ sudo pvcreate /dev/sd{c,d,e,f,g,h,i}1
sudo pvs
  Physical volume "/dev/sdc1" successfully created.
  Physical volume "/dev/sdd1" successfully created.
  Physical volume "/dev/sde1" successfully created.
  Physical volume "/dev/sdf1" successfully created.
  Physical volume "/dev/sdg1" successfully created.
  Physical volume "/dev/sdh1" successfully created.
  Physical volume "/dev/sdi1" successfully created.
  PV         VG Fmt  Attr PSize  PFree
  /dev/sdc1     lvm2 ---  <2,00g <2,00g
  /dev/sdd1     lvm2 ---  <2,00g <2,00g
  /dev/sde1     lvm2 ---  <2,00g <2,00g
  /dev/sdf1     lvm2 ---  <2,00g <2,00g
  /dev/sdg1     lvm2 ---  <2,00g <2,00g
  /dev/sdh1     lvm2 ---  <2,00g <2,00g
  /dev/sdi1     lvm2 ---  <2,00g <2,00g
sap-1@linux:~$

```

#### Линейный том `gr01/lv_linear`

Создана группа томов `gr01` и логический том `lv_linear` объёмом 3 ГБ. Вывод `lsblk`, `vgs`, `lvs`, `lvdisplay` и `vgdisplay` показывает структуру тома, его состояние и параметры группы. На логическом томе создана файловая система ext4 и выполнено монтирование в `/mnt/vol1`.

```text
sap-1@linux:~$ lsblk
NAME               MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda                  8:0    0   20G  0 disk
├─sda1               8:1    0 18,9G  0 part /
├─sda2               8:2    0    1K  0 part
└─sda5               8:5    0  1,1G  0 part [SWAP]
sdb                  8:16   0    2G  0 disk
└─sdb1               8:17   0    2G  0 part
sdc                  8:32   0    2G  0 disk
└─sdc1               8:33   0    2G  0 part
  └─gr01-lv_linear 254:0    0    3G  0 lvm  /mnt/vol1
sdd                  8:48   0    2G  0 disk
└─sdd1               8:49   0    2G  0 part
  └─gr01-lv_linear 254:0    0    3G  0 lvm  /mnt/vol1
sde                  8:64   0    2G  0 disk
└─sde1               8:65   0    2G  0 part
sdf                  8:80   0    2G  0 disk
└─sdf1               8:81   0    2G  0 part
sdg                  8:96   0    2G  0 disk
└─sdg1               8:97   0    2G  0 part
sdh                  8:112  0    2G  0 disk
└─sdh1               8:113  0    2G  0 part
sdi                  8:128  0    2G  0 disk
└─sdi1               8:129  0    2G  0 part
sr0                 11:0    1 1024M  1 rom
sap-1@linux:~$ sudo vgs
  VG   #PV #LV #SN Attr   VSize VFree
  gr01   2   1   0 wz--n- 3,99g 1016,00m
sap-1@linux:~$ sudo lvs
  LV        VG   Attr       LSize Pool Origin Data%  Meta%  Move Log Cpy%Sync Convert
  lv_linear gr01 -wi-ao---- 3,00g                                     
sap-1@linux:~$ sudo lvdisplay /dev/gr01/lv_linear
  --- Logical volume ---
  LV Path                /dev/gr01/lv_linear
  LV Name                lv_linear
  VG Name                gr01
  LV UUID                42wEMn-zOAk-qoSn-OmqO-eeC5-dmB9-jRFpwm
  LV Write Access        read/write
  LV Creation host, time linux, 2026-12-08 23:46:02 +0300
  LV Status              available
  # open                 1
  LV Size                3,00 GiB
  Current LE             768
  Segments               2
  Allocation             inherit
  Read ahead sectors     auto
  - currently set to     256
  Block device           254:0

sap-1@linux:~$ df -hT
Файловая система           Тип      Размер Использовано  Дост Использовано% Cмонтировано в
udev                       devtmpfs   949M            0  949M            0% /dev
tmpfs                      tmpfs      198M         1,3M  197M            1% /run
/dev/sda1                  ext4        19G         6,8G   11G           39% /
tmpfs                      tmpfs      987M          16K  987M            1% /dev/shm
tmpfs                      tmpfs      5,0M         8,0K  5,0M            1% /run/lock
tmpfs                      tmpfs      1,0M            0  1,0M            0% /run/credentials/systemd-journald.service
tmpfs                      tmpfs      987M          16K  987M            1% /tmp
tmpfs                      tmpfs      198M          88K  198M            1% /run/user/1000
tmpfs                      tmpfs      198M          60K  198M            1% /run/user/1001
/dev/mapper/gr01-lv_linear ext4       2,9G         792K  2,8G            1% /mnt/vol1
sap-1@linux:~$
sap-1@linux:~$ sudo vgdisplay gr01
[sudo] пароль для sap-1:
  --- Volume group ---
  VG Name               gr01
  System ID
  Format                lvm2
  Metadata Areas        3
  Metadata Sequence No  4
  VG Access             read/write
  VG Status             resizable
  MAX LV                0
  Cur LV                1
  Open LV               1
  Max PV                0
  Cur PV                3
  Act PV                3
  VG Size               <5,99 GiB
  PE Size               4,00 MiB
  Total PE              1533
  Alloc PE / Size       1024 / 4,00 GiB
  Free  PE / Size       509 / <1,99 GiB
  VG UUID               6sfXeZ-tyP0-rUur-VTSw-sh2L-IKrT-t7QMBU

```

#### Чередующийся том `gr02/lv_stripe`

Для группы `gr02` создан логический том `lv_stripe`, распределяющий данные по двум физическим томам. По выводу `lvs` тип сегмента определяется как `striped`, число полос — 2. Файловая система ext4 смонтирована в `/mnt/vol2`.

```text
sap-1@linux:~$ sudo vgdisplay gr02
sudo lvdisplay /dev/gr02/lv_stripe
sudo lvs -a -o name,lv_size,segtype,stripes,devices
df -hT
  --- Volume group ---
  VG Name               gr02
  System ID
  Format                lvm2
  Metadata Areas        2
  Metadata Sequence No  2
  VG Access             read/write
  VG Status             resizable
  MAX LV                0
  Cur LV                1
  Open LV               1
  Max PV                0
  Cur PV                2
  Act PV                2
  VG Size               3,99 GiB
  PE Size               4,00 MiB
  Total PE              1022
  Alloc PE / Size       1022 / 3,99 GiB
  Free  PE / Size       0 / 0
  VG UUID               aIymFk-CVdM-Ds2Q-6XEw-URcT-AjYT-fM7ZAt

  --- Logical volume ---
  LV Path                /dev/gr02/lv_stripe
  LV Name                lv_stripe
  VG Name                gr02
  LV UUID                pfZU9I-e2wO-udji-9YwU-63la-4DwM-BTDsKQ
  LV Write Access        read/write
  LV Creation host, time linux, 2026-12-08 23:51:54 +0300
  LV Status              available
  # open                 1
  LV Size                3,99 GiB
  Current LE             1022
  Segments               1
  Allocation             inherit
  Read ahead sectors     auto
  - currently set to     512
  Block device           254:1

  LV        LSize Type    #Str Devices
  lv_linear 3,00g linear     1 /dev/sdc1(0)
  lv_linear 3,00g linear     1 /dev/sdd1(0)
  lv_stripe 3,99g striped    2 /dev/sde1(0),/dev/sdf1(0)
Файловая система           Тип      Размер Использовано  Дост Использовано% Cмонтировано в
udev                       devtmpfs   949M            0  949M            0% /dev
tmpfs                      tmpfs      198M         1,3M  197M            1% /run
/dev/sda1                  ext4        19G         6,8G   11G           39% /
tmpfs                      tmpfs      987M          16K  987M            1% /dev/shm
tmpfs                      tmpfs      5,0M         8,0K  5,0M            1% /run/lock
tmpfs                      tmpfs      1,0M            0  1,0M            0% /run/credentials/systemd-journald.service
tmpfs                      tmpfs      987M          16K  987M            1% /tmp
tmpfs                      tmpfs      198M          88K  198M            1% /run/user/1000
tmpfs                      tmpfs      198M          60K  198M            1% /run/user/1001
/dev/mapper/gr01-lv_linear ext4       2,9G         792K  2,8G            1% /mnt/vol1
/dev/mapper/gr02-lv_stripe ext4       3,9G         1,1M  3,7G            1% /mnt/vol2
sap-1@linux:~$
```

#### Зеркальный том `gr03/lv_mirror`

Создана группа `gr03` и зеркальный логический том `lv_mirror` объёмом 1 ГБ с типом `raid1`. Синхронизация копий проверена командой `lvs -a -o name,copy_percent,devices`: значение `Cpy%Sync` достигло 100 %. На томе создана файловая система ext4 и выполнено монтирование в `/mnt/vol3`.

```text
sap-1@linux:~$ sudo vgcreate gr03 /dev/sdg1 /dev/sdh1
sudo lvcreate --type raid1 -m 1 -n lv_mirror -L 1G gr03
sudo lvs -a -o name,copy_percent,devices
  Volume group "gr03" successfully created
  Logical volume "lv_mirror" created.
  LV                   Cpy%Sync Devices                               
  lv_linear                     /dev/sdc1(0)                          
  lv_linear                     /dev/sdd1(0)                          
  lv_stripe                     /dev/sde1(0),/dev/sdf1(0)             
  lv_mirror            18,77    lv_mirror_rimage_0(0),lv_mirror_rimage_1(0)
  [lv_mirror_rimage_0]          /dev/sdg1(1)                          
  [lv_mirror_rimage_1]          /dev/sdh1(1)                          
  [lv_mirror_rmeta_0]           /dev/sdg1(0)                          
  [lv_mirror_rmeta_1]           /dev/sdh1(0)                          
sap-1@linux:~$ sudo lvs -a -o name,copy_percent,devices
  LV                   Cpy%Sync Devices                               
  lv_linear                     /dev/sdc1(0)                          
  lv_linear                     /dev/sdd1(0)                          
  lv_stripe                     /dev/sde1(0),/dev/sdf1(0)             
  lv_mirror            100,00   lv_mirror_rimage_0(0),lv_mirror_rimage_1(0)
  [lv_mirror_rimage_0]          /dev/sdg1(1)                          
  [lv_mirror_rimage_1]          /dev/sdh1(1)                          
  [lv_mirror_rmeta_0]           /dev/sdg1(0)                          
  [lv_mirror_rmeta_1]           /dev/sdh1(0)                          
sap-1@linux:~$ sudo mkfs.ext4 /dev/gr03/lv_mirror
sudo mount /dev/gr03/lv_mirror /mnt/vol3
sudo vgdisplay gr03
sudo lvdisplay /dev/gr03/lv_mirror
df -hT
mke2fs 1.47.2 (1-Jan-2025)
Creating filesystem with 262144 4k blocks and 65536 inodes
Filesystem UUID: 1ba4c89b-d6ea-43ff-8270-e5fd918818d1
Superblock backups stored on blocks:
        32768, 98304, 163840, 229376

Allocating group tables: done
Writing inode tables: done
Creating journal (8192 blocks): done
Writing superblocks and filesystem accounting information: done

  --- Volume group ---
  VG Name               gr03
  System ID
  Format                lvm2
  Metadata Areas        2
  Metadata Sequence No  3
  VG Access             read/write
  VG Status             resizable
  MAX LV                0
  Cur LV                1
  Open LV               1
  Max PV                0
  Cur PV                2
  Act PV                2
  VG Size               3,99 GiB
  PE Size               4,00 MiB
  Total PE              1022
  Alloc PE / Size       514 / <2,01 GiB
  Free  PE / Size       508 / 1,98 GiB
  VG UUID               4NnfeL-fMhN-g0UD-Vkwg-8WsA-PqNv-jilwRK

  --- Logical volume ---
  LV Path                /dev/gr03/lv_mirror
  LV Name                lv_mirror
  VG Name                gr03
  LV UUID                b0tk2S-AjJY-HOcJ-ZCCR-hFKo-SNU2-S6XU1P
  LV Write Access        read/write
  LV Creation host, time linux, 2026-12-08 23:53:30 +0300
  LV Status              available
  # open                 1
  LV Size                1,00 GiB
  Current LE             256
  Mirrored volumes       2
  Segments               1
  Allocation             inherit
  Read ahead sectors     auto
  - currently set to     256
  Block device           254:6

Файловая система           Тип      Размер Использовано  Дост Использовано% Cмонтировано в
udev                       devtmpfs   949M            0  949M            0% /dev
tmpfs                      tmpfs      198M         1,4M  197M            1% /run
/dev/sda1                  ext4        19G         6,8G   11G           39% /
tmpfs                      tmpfs      987M          16K  987M            1% /dev/shm
tmpfs                      tmpfs      5,0M         8,0K  5,0M            1% /run/lock
tmpfs                      tmpfs      1,0M            0  1,0M            0% /run/credentials/systemd-journald.service
tmpfs                      tmpfs      987M          16K  987M            1% /tmp
tmpfs                      tmpfs      198M          88K  198M            1% /run/user/1000
tmpfs                      tmpfs      198M          60K  198M            1% /run/user/1001
/dev/mapper/gr01-lv_linear ext4       2,9G         792K  2,8G            1% /mnt/vol1
/dev/mapper/gr02-lv_stripe ext4       3,9G         1,1M  3,7G            1% /mnt/vol2
/dev/mapper/gr03-lv_mirror ext4       974M         280K  906M            1% /mnt/vol3
sap-1@linux:~$
```

#### Расширение линейного тома

К группе `gr01` добавлен ещё один физический том. Командой `lvextend -r` логический том `lv_linear` и файловая система ext4 увеличены на 1 ГБ без размонтирования. Выводы `lsblk`, `lvs`, `vgs` и `df -h` позволяют сравнить состояние до и после расширения.

```text
sap-1@linux:~$ lsblk
sudo lvs
sudo vgs
df -h
NAME                        MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda                           8:0    0   20G  0 disk
├─sda1                        8:1    0 18,9G  0 part /
├─sda2                        8:2    0    1K  0 part
└─sda5                        8:5    0  1,1G  0 part [SWAP]
sdb                           8:16   0    2G  0 disk
└─sdb1                        8:17   0    2G  0 part
sdc                           8:32   0    2G  0 disk
└─sdc1                        8:33   0    2G  0 part
  └─gr01-lv_linear          254:0    0    3G  0 lvm  /mnt/vol1
sdd                           8:48   0    2G  0 disk
└─sdd1                        8:49   0    2G  0 part
  └─gr01-lv_linear          254:0    0    3G  0 lvm  /mnt/vol1
sde                           8:64   0    2G  0 disk
└─sde1                        8:65   0    2G  0 part
  └─gr02-lv_stripe          254:1    0    4G  0 lvm  /mnt/vol2
sdf                           8:80   0    2G  0 disk
└─sdf1                        8:81   0    2G  0 part
  └─gr02-lv_stripe          254:1    0    4G  0 lvm  /mnt/vol2
sdg                           8:96   0    2G  0 disk
└─sdg1                        8:97   0    2G  0 part
  ├─gr03-lv_mirror_rmeta_0  254:2    0    4M  0 lvm
  │ └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
  └─gr03-lv_mirror_rimage_0 254:3    0    1G  0 lvm
    └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
sdh                           8:112  0    2G  0 disk
└─sdh1                        8:113  0    2G  0 part
  ├─gr03-lv_mirror_rmeta_1  254:4    0    4M  0 lvm
  │ └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
  └─gr03-lv_mirror_rimage_1 254:5    0    1G  0 lvm
    └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
sdi                           8:128  0    2G  0 disk
└─sdi1                        8:129  0    2G  0 part
sr0                          11:0    1 1024M  1 rom
  LV        VG   Attr       LSize Pool Origin Data%  Meta%  Move Log Cpy%Sync Convert
  lv_linear gr01 -wi-ao---- 3,00g                                     
  lv_stripe gr02 -wi-ao---- 3,99g                                     
  lv_mirror gr03 rwi-aor--- 1,00g                                    100,00
  VG   #PV #LV #SN Attr   VSize VFree
  gr01   2   1   0 wz--n- 3,99g 1016,00m
  gr02   2   1   0 wz--n- 3,99g       0
  gr03   2   1   0 wz--n- 3,99g    1,98g
Файловая система           Размер Использовано  Дост Использовано% Cмонтировано в
udev                         949M            0  949M            0% /dev
tmpfs                        198M         1,4M  197M            1% /run
/dev/sda1                     19G         6,8G   11G           39% /
tmpfs                        987M          16K  987M            1% /dev/shm
tmpfs                        5,0M         8,0K  5,0M            1% /run/lock
tmpfs                        1,0M            0  1,0M            0% /run/credentials/systemd-journald.service
tmpfs                        987M          16K  987M            1% /tmp
tmpfs                        198M          88K  198M            1% /run/user/1000
tmpfs                        198M          60K  198M            1% /run/user/1001
/dev/mapper/gr01-lv_linear   2,9G         792K  2,8G            1% /mnt/vol1
/dev/mapper/gr02-lv_stripe   3,9G         1,1M  3,7G            1% /mnt/vol2
/dev/mapper/gr03-lv_mirror   974M         280K  906M            1% /mnt/vol3
sap-1@linux:~$ sudo vgextend gr01 /dev/sdi1
sudo lvextend -r -L +1G gr01/lv_linear
  Volume group "gr01" successfully extended
  File system ext4 found on gr01/lv_linear mounted at /mnt/vol1.
  Size of logical volume gr01/lv_linear changed from 3,00 GiB (768 extents) to 4,00 GiB (1024 extents).
  Extending file system ext4 to 4,00 GiB (4294967296 bytes) on gr01/lv_linear...
resize2fs /dev/gr01/lv_linear
resize2fs 1.47.2 (1-Jan-2025)
Filesystem at /dev/gr01/lv_linear is mounted on /mnt/vol1; on-line resizing required
old_desc_blocks = 1, new_desc_blocks = 1
The filesystem on /dev/gr01/lv_linear is now 1048576 (4k) blocks long.

resize2fs done
  Extended file system ext4 on gr01/lv_linear.
  Logical volume gr01/lv_linear successfully resized.
sap-1@linux:~$ lsblk
sudo lvs
sudo vgs
df -h
NAME                        MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda                           8:0    0   20G  0 disk
├─sda1                        8:1    0 18,9G  0 part /
├─sda2                        8:2    0    1K  0 part
└─sda5                        8:5    0  1,1G  0 part [SWAP]
sdb                           8:16   0    2G  0 disk
└─sdb1                        8:17   0    2G  0 part
sdc                           8:32   0    2G  0 disk
└─sdc1                        8:33   0    2G  0 part
  └─gr01-lv_linear          254:0    0    4G  0 lvm  /mnt/vol1
sdd                           8:48   0    2G  0 disk
└─sdd1                        8:49   0    2G  0 part
  └─gr01-lv_linear          254:0    0    4G  0 lvm  /mnt/vol1
sde                           8:64   0    2G  0 disk
└─sde1                        8:65   0    2G  0 part
  └─gr02-lv_stripe          254:1    0    4G  0 lvm  /mnt/vol2
sdf                           8:80   0    2G  0 disk
└─sdf1                        8:81   0    2G  0 part
  └─gr02-lv_stripe          254:1    0    4G  0 lvm  /mnt/vol2
sdg                           8:96   0    2G  0 disk
└─sdg1                        8:97   0    2G  0 part
  ├─gr03-lv_mirror_rmeta_0  254:2    0    4M  0 lvm
  │ └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
  └─gr03-lv_mirror_rimage_0 254:3    0    1G  0 lvm
    └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
sdh                           8:112  0    2G  0 disk
└─sdh1                        8:113  0    2G  0 part
  ├─gr03-lv_mirror_rmeta_1  254:4    0    4M  0 lvm
  │ └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
  └─gr03-lv_mirror_rimage_1 254:5    0    1G  0 lvm
    └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
sdi                           8:128  0    2G  0 disk
└─sdi1                        8:129  0    2G  0 part
  └─gr01-lv_linear          254:0    0    4G  0 lvm  /mnt/vol1
sr0                          11:0    1 1024M  1 rom
  LV        VG   Attr       LSize Pool Origin Data%  Meta%  Move Log Cpy%Sync Convert
  lv_linear gr01 -wi-ao---- 4,00g                                     
  lv_stripe gr02 -wi-ao---- 3,99g                                     
  lv_mirror gr03 rwi-aor--- 1,00g                                    100,00
  VG   #PV #LV #SN Attr   VSize  VFree
  gr01   3   1   0 wz--n- <5,99g <1,99g
  gr02   2   1   0 wz--n-  3,99g     0
  gr03   2   1   0 wz--n-  3,99g  1,98g
Файловая система           Размер Использовано  Дост Использовано% Cмонтировано в
udev                         949M            0  949M            0% /dev
tmpfs                        198M         1,4M  197M            1% /run
/dev/sda1                     19G         6,8G   11G           39% /
tmpfs                        987M          16K  987M            1% /dev/shm
tmpfs                        5,0M         8,0K  5,0M            1% /run/lock
tmpfs                        1,0M            0  1,0M            0% /run/credentials/systemd-journald.service
tmpfs                        987M          16K  987M            1% /tmp
tmpfs                        198M          88K  198M            1% /run/user/1000
tmpfs                        198M          60K  198M            1% /run/user/1001
/dev/mapper/gr01-lv_linear   3,9G         792K  3,7G            1% /mnt/vol1
/dev/mapper/gr02-lv_stripe   3,9G         1,1M  3,7G            1% /mnt/vol2
/dev/mapper/gr03-lv_mirror   974M         280K  906M            1% /mnt/vol3
sap-1@linux:~$
```

### Часть 5. Автоматическое монтирование

В `/etc/fstab` добавлены записи для трёх логических томов. В качестве идентификаторов файловых систем используются UUID, а среди параметров монтирования указана опция `nofail`. Вывод `findmnt -t ext4` подтверждает наличие точек монтирования `/mnt/vol1`, `/mnt/vol2` и `/mnt/vol3`.

```text
sap-1@linux:~$ cat /etc/fstab
findmnt -t ext4
# /etc/fstab: static file system information.
#
# Use 'blkid' to print the universally unique identifier for a
# device; this may be used with UUID= as a more robust way to name devices
# that works even if disks are added and removed. See fstab(5).
#
# systemd generates mount units based on this file, see systemd.mount(5).
# Please run 'systemctl daemon-reload' after making changes here.
#
# <file system> <mount point>   <type>  <options>       <dump>  <pass>
# / was on /dev/sda1 during installation
UUID=4190c182-92e5-431e-a72a-a87dfd2079ac /               ext4    errors=remount-ro 0       1
# swap was on /dev/sda5 during installation
UUID=9030d606-1609-40f2-a043-00d3875e1b0e none            swap    sw              0       0
/dev/sr0        /media/cdrom0   udf,iso9660 user,noauto     0       0
UUID=cd82a4de-479f-4b3f-80ff-9164fc2366bb  /mnt/vol1  ext4  defaults,nofail  0  2
UUID=65d846c0-56f1-451f-9d86-ccf63f34260a  /mnt/vol2  ext4  defaults,nofail  0  2
UUID=1ba4c89b-d6ea-43ff-8270-e5fd918818d1  /mnt/vol3  ext4  defaults,nofail  0  2
TARGET     SOURCE                     FSTYPE OPTIONS
/          /dev/sda1                  ext4   rw,relatime,errors=remoun
├─/mnt/vol3
│          /dev/mapper/gr03-lv_mirror ext4   rw,relatime
├─/mnt/vol2
│          /dev/mapper/gr02-lv_stripe ext4   rw,relatime,stripe=32
└─/mnt/vol1
           /dev/mapper/gr01-lv_linear ext4   rw,relatime
sap-1@linux:~$
```

### Часть 6. Отказоустойчивость и снапшоты

#### Сценарий А. Авария диска в зеркале

Перед моделированием отказа на зеркальном томе `/mnt/vol3` создан файл `important.txt`. После отключения одного из дисков зеркала сохранность данных проверялась по содержимому этого файла.

```text
sap-1@linux:~$ echo "важные данные зеркала $(date)" | sudo tee /mnt/vol3/important.txt
sync
cat /mnt/vol3/important.txt
важные данные зеркала Ср 09 дек 2026 08:08:34 MSK
важные данные зеркала Ср 09 дек 2026 08:08:34 MSK
```

После удаления диска проверено состояние блочных устройств и системных журналов. В сообщениях LVM зафиксировано отсутствие одного физического тома группы `gr03`.

```text
sap-1@linux:~$ lsblk
findmnt /mnt/vol3
sudo journalctl -b | grep -i gr03
sudo dmesg | grep -iE 'lvm|device-mapper|I/O error' | tail -20
NAME               MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda                  8:0    0   20G  0 disk
├─sda1               8:1    0 18,9G  0 part /
├─sda2               8:2    0    1K  0 part
└─sda5               8:5    0  1,1G  0 part [SWAP]
sdb                  8:16   0    2G  0 disk
└─sdb1               8:17   0    2G  0 part
  └─gr01-lv_linear 254:1    0    4G  0 lvm  /mnt/vol1
sdc                  8:32   0    2G  0 disk
└─sdc1               8:33   0    2G  0 part
  └─gr01-lv_linear 254:1    0    4G  0 lvm  /mnt/vol1
sdd                  8:48   0    2G  0 disk
└─sdd1               8:49   0    2G  0 part
  └─gr01-lv_linear 254:1    0    4G  0 lvm  /mnt/vol1
sde                  8:64   0    2G  0 disk
└─sde1               8:65   0    2G  0 part
  └─gr02-lv_stripe 254:0    0    4G  0 lvm  /mnt/vol2
sdf                  8:80   0    2G  0 disk
└─sdf1               8:81   0    2G  0 part
  └─gr02-lv_stripe 254:0    0    4G  0 lvm  /mnt/vol2
sdg                  8:96   0    2G  0 disk
└─sdg1               8:97   0    2G  0 part
sdh                  8:112  0    2G  0 disk
└─sdh1               8:113  0    2G  0 part
sr0                 11:0    1 1024M  1 rom
[sudo] пароль для sap-1:
дек 09 08:17:52 linux lvm[315]:   WARNING: VG gr03 is missing PV ZPIwNL-lV5y-0QQB-DatO-WSM2-zvyt-d6Ab4K (last written to /dev/sdh1).
дек 09 08:17:55 linux lvm[479]: PV /dev/sdg1 online, VG gr03 incomplete (need 1).
[    6.482269] device-mapper: core: CONFIG_IMA_DISABLE_HTABLE is disabled. Duplicate IMA measurements will not be recorded in the IMA log.
[    6.482297] device-mapper: uevent: version 1.0.3
[    6.482622] device-mapper: ioctl: 4.48.0-ioctl (2023-03-01) initialised: dm-devel@lists.linux.dev
[    8.409191] systemd[1]: Listening on dm-event.socket - Device-mapper event daemon FIFOs.
[    8.409252] systemd[1]: Listening on lvm2-lvmpolld.socket - LVM2 poll daemon socket.
[    8.539490] systemd[1]: Starting lvm2-monitor.service - Monitoring of LVM2 mirrors, snapshots etc. using dmeventd or progress polling...
[    9.069501] systemd[1]: Finished lvm2-monitor.service - Monitoring of LVM2 mirrors, snapshots etc. using dmeventd or progress polling.

```

Диагностика командами `pvs`, `vgs` и `lvs -a -o+devices` подтвердила, что один PV отсутствует, а зеркальный том находится в деградированном состоянии.

```text
sap-1@linux:~$ sudo pvs
sudo vgs
sudo lvs -a -o+devices
  WARNING: Couldn't find device with uuid ZPIwNL-lV5y-0QQB-DatO-WSM2-zvyt-d6Ab4K.
  WARNING: VG gr03 is missing PV ZPIwNL-lV5y-0QQB-DatO-WSM2-zvyt-d6Ab4K (last written to /dev/sdh1).
  PV         VG   Fmt  Attr PSize  PFree
  /dev/sdb1  gr01 lvm2 a--  <2,00g   <1,99g
  /dev/sdc1  gr01 lvm2 a--  <2,00g       0
  /dev/sdd1  gr01 lvm2 a--  <2,00g       0
  /dev/sde1  gr02 lvm2 a--  <2,00g       0
  /dev/sdf1  gr02 lvm2 a--  <2,00g       0
  /dev/sdg1  gr03 lvm2 a--  <2,00g 1016,00m
  [unknown]  gr03 lvm2 a-m  <2,00g 1016,00m
  WARNING: Couldn't find device with uuid ZPIwNL-lV5y-0QQB-DatO-WSM2-zvyt-d6Ab4K.
  WARNING: VG gr03 is missing PV ZPIwNL-lV5y-0QQB-DatO-WSM2-zvyt-d6Ab4K (last written to /dev/sdh1).
  VG   #PV #LV #SN Attr   VSize  VFree
  gr01   3   1   0 wz--n- <5,99g <1,99g
  gr02   2   1   0 wz--n-  3,99g     0
  gr03   2   1   0 wz-pn-  3,99g  1,98g
  WARNING: Couldn't find device with uuid ZPIwNL-lV5y-0QQB-DatO-WSM2-zvyt-d6Ab4K.
  WARNING: VG gr03 is missing PV ZPIwNL-lV5y-0QQB-DatO-WSM2-zvyt-d6Ab4K (last written to /dev/sdh1).
  LV                   VG   Attr       LSize Pool Origin Data%  Meta%  Move Log Cpy%Sync Convert Devices
  lv_linear            gr01 -wi-ao---- 4,00g                                                     /dev/sdc1(0)
  lv_linear            gr01 -wi-ao---- 4,00g                                                     /dev/sdd1(0)
  lv_linear            gr01 -wi-ao---- 4,00g                                                     /dev/sdb1(0)
  lv_stripe            gr02 -wi-ao---- 3,99g                                                     /dev/sde1(0),/dev/sdf1(0)
  lv_mirror            gr03 rwi---r-p- 1,00g                                                     lv_mirror_rimage_0(0),lv_mirror_rimage_1(0)
  [lv_mirror_rimage_0] gr03 Iwi---r--- 1,00g                                                     /dev/sdg1(1)
  [lv_mirror_rimage_1] gr03 Iwi---r-p- 1,00g                                                     [unknown](1)
  [lv_mirror_rmeta_0]  gr03 ewi---r--- 4,00m                                                     /dev/sdg1(0)
  [lv_mirror_rmeta_1]  gr03 ewi---r-p- 4,00m                                                     [unknown](0)
sap-1@linux:~$
```

Том активирован в аварийном режиме с параметром `--activationmode degraded`, после чего файловая система смонтирована. Проверка `important.txt` показала, что данные доступны и сохранились.

```text
sap-1@linux:~$ sudo vgchange -ay --activationmode degraded gr03
sudo mount /dev/gr03/lv_mirror /mnt/vol3
cat /mnt/vol3/important.txt
  WARNING: Couldn't find device with uuid ZPIwNL-lV5y-0QQB-DatO-WSM2-zvyt-d6Ab4K.
  WARNING: VG gr03 is missing PV ZPIwNL-lV5y-0QQB-DatO-WSM2-zvyt-d6Ab4K (last written to /dev/sdh1).
  1 logical volume(s) in volume group "gr03" now active
важные данные зеркала Ср 09 дек 2026 08:08:34 MSK
sap-1@linux:~$
```

Для восстановления избыточности подготовлен новый раздел, инициализированный как PV и добавленный в `gr03`. Затем выполнены `lvconvert --repair` и `vgreduce --removemissing`. Итоговый вывод показывает два физических тома в группе `gr03` и синхронизацию зеркала на 100 %.

```text
sap-1@linux:~$ sudo vgchange -ay --activationmode degraded gr03
sudo mount /dev/gr03/lv_mirror /mnt/vol3
cat /mnt/vol3/important.txt
  WARNING: Couldn't find device with uuid ZPIwNL-lV5y-0QQB-DatO-WSM2-zvyt-d6Ab4K.
  WARNING: VG gr03 is missing PV ZPIwNL-lV5y-0QQB-DatO-WSM2-zvyt-d6Ab4K (last written to /dev/sdh1).
  1 logical volume(s) in volume group "gr03" now active
важные данные зеркала Ср 09 дек 2026 08:08:34 MSK
sap-1@linux:~$ printf 'label: gpt\ntype=E6D6D379-F507-44C2-A23C-238F2A3DF928\n' | sudo sfdisk /dev/sdh
sudo pvcreate /dev/sdh1
sudo vgextend gr03 /dev/sdh1
sudo lvconvert --repair gr03/lv_mirror
sudo vgreduce --removemissing gr03
Проверяется, чтобы сейчас никто не использовал этот диск... ОК
Диск /dev/sdh: 2 GiB, 2147483648 байт, 4194304 секторов
Disk model: VBOX HARDDISK
Единицы: секторов по 1 * 512 = 512 байт
Размер сектора (логический/физический): 512 байт / 512 байт
Размер I/O (минимальный/оптимальный): 512 байт / 512 байт
Тип метки диска: gpt
Идентификатор диска: 93854583-B7D8-48CF-8DC9-3FFF75706BF8

Старая ситуация:

Устр-во    начало   Конец Секторы Размер Тип
/dev/sdh1    2048 4192255 4190208     2G Файловая система Linux

>>> Заголовок скрипта принят.
>>> Created a new GPT disklabel (GUID: 2FC824CE-A1DE-4B55-9B96-F6F035A9C488).
/dev/sdh1: Создан новый раздел 1 с типом 'Linux LVM' и размером 2 GiB.
Partition #1 contains a ext4 signature.
/dev/sdh2: Done.

Новая ситуация:
Тип метки диска: gpt
Идентификатор диска: 2FC824CE-A1DE-4B55-9B96-F6F035A9C488

Устр-во    начало   Конец Секторы Размер Тип
/dev/sdh1    2048 4192255 4190208     2G Linux LVM

Таблица разделов была изменена
Вызывается ioctl() для перечитывания таблицы разделов.
Синхронизируются диски.
WARNING: ext4 signature detected on /dev/sdh1 at offset 1080. Wipe it? [y/n]: y
  WARNING: Invalid input 'y'.
WARNING: ext4 signature detected on /dev/sdh1 at offset 1080. Wipe it? [y/n]: y
  Wiping ext4 signature on /dev/sdh1.
  Physical volume "/dev/sdh1" successfully created.
  WARNING: Couldn't find device with uuid ZPIwNL-lV5y-0QQB-DatO-WSM2-zvyt-d6Ab4K.
  WARNING: VG gr03 is missing PV ZPIwNL-lV5y-0QQB-DatO-WSM2-zvyt-d6Ab4K (last written to /dev/sdh1).
  WARNING: Couldn't find device with uuid ZPIwNL-lV5y-0QQB-DatO-WSM2-zvyt-d6Ab4K.
  WARNING: Couldn't find device with uuid ZPIwNL-lV5y-0QQB-DatO-WSM2-zvyt-d6Ab4K.
  Volume group "gr03" successfully extended
  WARNING: Couldn't find device with uuid ZPIwNL-lV5y-0QQB-DatO-WSM2-zvyt-d6Ab4K.
  WARNING: VG gr03 is missing PV ZPIwNL-lV5y-0QQB-DatO-WSM2-zvyt-d6Ab4K (last written to [unknown]).
  WARNING: Couldn't find device with uuid ZPIwNL-lV5y-0QQB-DatO-WSM2-zvyt-d6Ab4K.
Attempt to replace failed RAID images (requires full device resync)? [y/n]: y
  WARNING: Couldn't find device with uuid ZPIwNL-lV5y-0QQB-DatO-WSM2-zvyt-d6Ab4K.
  WARNING: Couldn't find device with uuid ZPIwNL-lV5y-0QQB-DatO-WSM2-zvyt-d6Ab4K.
  Faulty devices in gr03/lv_mirror successfully replaced.
  WARNING: Couldn't find device with uuid ZPIwNL-lV5y-0QQB-DatO-WSM2-zvyt-d6Ab4K.
  WARNING: VG gr03 is missing PV ZPIwNL-lV5y-0QQB-DatO-WSM2-zvyt-d6Ab4K (last written to [unknown]).
  WARNING: Couldn't find device with uuid ZPIwNL-lV5y-0QQB-DatO-WSM2-zvyt-d6Ab4K.
  Wrote out consistent volume group gr03.
sap-1@linux:~$ sudo pvs
sudo vgs
sudo lvs -a -o name,copy_percent,devices
  PV         VG   Fmt  Attr PSize  PFree
  /dev/sdb1  gr01 lvm2 a--  <2,00g   <1,99g
  /dev/sdc1  gr01 lvm2 a--  <2,00g       0
  /dev/sdd1  gr01 lvm2 a--  <2,00g       0
  /dev/sde1  gr02 lvm2 a--  <2,00g       0
  /dev/sdf1  gr02 lvm2 a--  <2,00g       0
  /dev/sdg1  gr03 lvm2 a--  <2,00g 1016,00m
  /dev/sdh1  gr03 lvm2 a--  <2,00g 1016,00m
  VG   #PV #LV #SN Attr   VSize  VFree
  gr01   3   1   0 wz--n- <5,99g <1,99g
  gr02   2   1   0 wz--n-  3,99g     0
  gr03   2   1   0 wz--n-  3,99g  1,98g
  LV                   Cpy%Sync Devices
  lv_linear                     /dev/sdc1(0)
  lv_linear                     /dev/sdd1(0)
  lv_linear                     /dev/sdb1(0)
  lv_stripe                     /dev/sde1(0),/dev/sdf1(0)
  lv_mirror            100,00   lv_mirror_rimage_0(0),lv_mirror_rimage_1(0)
  [lv_mirror_rimage_0]          /dev/sdg1(1)
  [lv_mirror_rimage_1]          /dev/sdh1(1)
  [lv_mirror_rmeta_0]           /dev/sdg1(0)
  [lv_mirror_rmeta_1]           /dev/sdh1(0)
sap-1@linux:~$
```

#### Сценарий Б. Резервная копия активно изменяемых данных

Для проверки согласованности резервной копии на `/mnt/vol1` выполнялась непрерывная запись времени в файл `live.txt`. Затем создан снапшот `snap1` объёмом 1 ГБ от `gr01/lv_linear` и смонтирован только для чтения в `/mnt/snap`.

Сравнение количества строк и содержимого `live.txt` в снапшоте и исходном томе показывает, что снапшот сохранил состояние на момент создания, тогда как в исходный файл продолжали добавляться новые записи. После проверки снапшот размонтирован и удалён.

```text
sap-1@linux:~$ sudo vgs gr01
sudo lvcreate -s -n snap1 -L 1G gr01/lv_linear
sudo lvs -a -o name,lv_size,origin,data_percent
[sudo] пароль для sap-1:
  VG   #PV #LV #SN Attr   VSize  VFree
  gr01   3   1   0 wz--n- <5,99g <1,99g
  Logical volume "snap1" created.
  LV                   LSize Origin    Data%
  lv_linear            4,00g
  snap1                1,00g lv_linear 0,01
  lv_stripe            3,99g
  lv_mirror            1,00g
  [lv_mirror_rimage_0] 1,00g
  [lv_mirror_rimage_1] 1,00g
  [lv_mirror_rmeta_0]  4,00m
  [lv_mirror_rmeta_1]  4,00m
sap-1@linux:~$sap-1@linux:~$ sudo mkdir -p /mnt/snap
sudo mount -o ro /dev/gr01/snap1 /mnt/snap
findmnt /mnt/snap
TARGET    SOURCE                 FSTYPE OPTIONS
/mnt/snap /dev/mapper/gr01-snap1 ext4   ro,relatime
sap-1@linux:~$sap-1@linux:~$ sudo wc -l /mnt/snap/live.txt /mnt/vol1/live.txt
sudo diff /mnt/snap/live.txt /mnt/vol1/live.txt
  305 /mnt/snap/live.txt
  323 /mnt/vol1/live.txt
  628 итого
305a306,323
> Ср 09 дек 2026 09:21:06 MSK
> Ср 09 дек 2026 09:21:09 MSK
> Ср 09 дек 2026 09:21:12 MSK
> Ср 09 дек 2026 09:21:15 MSK
> Ср 09 дек 2026 09:21:19 MSK
> Ср 09 дек 2026 09:21:22 MSK
> Ср 09 дек 2026 09:21:25 MSK
> Ср 09 дек 2026 09:21:28 MSK
> Ср 09 дек 2026 09:21:31 MSK
> Ср 09 дек 2026 09:21:34 MSK
> Ср 09 дек 2026 09:21:37 MSK
> Ср 09 дек 2026 09:21:40 MSK
> Ср 09 дек 2026 09:21:43 MSK
> Ср 09 дек 2026 09:21:46 MSK
> Ср 09 дек 2026 09:21:49 MSK
> Ср 09 дек 2026 09:21:52 MSK
> Ср 09 дек 2026 09:21:55 MSK
> Ср 09 дек 2026 09:21:58 MSK
sap-1@linux:~$sap-1@linux:~$ sudo umount /mnt/snap
sudo lvremove -y gr01/snap1
sudo lvs
  Logical volume "snap1" successfully removed.
  LV        VG   Attr       LSize Pool Origin Data%  Meta%  Move Log Cpy%Sync Convert
  lv_linear gr01 -wi-ao---- 4,00g                                           
  lv_stripe gr02 -wi-ao---- 3,99g                                           
  lv_mirror gr03 rwi-aor--- 1,00g                                    100,00 
sap-1@linux:~$

```

### Часть 7. Доработка скрипта инвентаризации

Скрипт `script_passport_v4.sh` запущен с правами root. Сформирован файл `PASSPORT/inventory.txt` в формате `v4`. В отчёт включены сведения о хосте, пользователе, каталоге, ядре и ОС, процессоре, памяти, оборудовании, учётных записях, SSH, процессах, SUID-файлах, дисках, разделах, файловых системах, точках монтирования и LVM.

#### Результат запуска скрипта и сформированный отчёт

```text
root@linux:/home/sap-1# cd /root
sudo ./script_passport_v4.sh
cat PASSPORT/inventory.txt
Готово! Отчёт: PASSPORT/inventory.txt
ОТЧЁТ ИНВЕНТАРИЗАЦИИ, формат v4
Дата: 2026-12-09 09:44:43

=== Информация о хосте ===
Wed Dec  9 09:44:39 MSK 2026
linux

=== Информация о пользователе ===
root
sap-1    sshd pts/0   Dec  9 09:44 (10.0.2.2)
user     seat0        Dec  9 09:43
user     tty2         Dec  9 09:43

=== Информация о каталоге ===
/root
total 156
drwxr-xr-x 4 root root   4096 Nov 24 23:58 PASSPORT
-rw------- 1 root root      0 Nov 24 23:37 nohup.out
-rwxrwxr-x 1 root root    121 Nov 24 22:15 script32
-rw-rw-r-- 1 root root 113529 Nov 24 23:43 script32.log
-rwxrwxr-x 1 root root   4736 Nov 25 00:00 script_passport_v3.sh
-rwxr-xr-x 1 root root  13187 Dec  9 09:40 script_passport_v4.sh
-r-xr-xr-x 1 root root   7048 Sep  9 22:07 vboxpostinstall.sh

=== Информация о ядре и ОС ===
6.12.107+deb13-amd64
x86_64
PRETTY_NAME="Debian GNU/Linux 13 (trixie)"

=== Информация о процессоре ===
CPU(s):                                  1
On-line CPU(s) list:                     0
Model name:                              11th Gen Intel(R) Core(TM) i3-1115G4 @ 3.00GHz
L1d cache:                               48 KiB (1 instance)
L1i cache:                               32 KiB (1 instance)
L2 cache:                                1.3 MiB (1 instance)
L3 cache:                                6 MiB (1 instance)
NUMA node0 CPU(s):                       0

=== Информация о памяти ===
               total        used        free      shared  buff/cache   available
Mem:           1.9Gi       851Mi       665Mi       6.3Mi       616Mi       1.1Gi
Swap:          1.1Gi          0B       1.1Gi

=== Информация о материнской плате ===
# dmidecode 3.6
Getting SMBIOS data from sysfs.
SMBIOS 2.5 present.

Handle 0x0008, DMI type 2, 15 bytes
Base Board Information
        Manufacturer: Oracle Corporation
        Product Name: VirtualBox
        Version: 1.2
        Serial Number: 0
        Asset Tag: Not Specified
        Features:
                Board is a hosting board
        Location In Chassis: Not Specified
        Chassis Handle: 0x0003
        Type: Motherboard
        Contained Object Handles: 0


=== Информация о BIOS ===
# dmidecode 3.6
Getting SMBIOS data from sysfs.
SMBIOS 2.5 present.

Handle 0x0000, DMI type 0, 24 bytes
BIOS Information
        Vendor: innotek GmbH
        Version: VirtualBox
        Release Date: 12/01/2006
        Address: 0xE0000
        Runtime Size: 128 kB
        ROM Size: 128 kB
        Characteristics:
                ISA is supported
                PCI is supported
                Boot from CD is supported
                Selectable boot is supported
                8042 keyboard services are supported (int 9h)
                CGA/mono video services are supported (int 10h)
                ACPI is supported
                Targeted content distribution is supported
        BIOS Revision: 0.1
        Firmware Revision: 0.1


=== Информация о PCI устройствах ===
00:00.0 Host bridge: Intel Corporation 440FX - 82441FX PMC [Natoma] (rev 02)
00:01.0 ISA bridge: Intel Corporation 82371SB PIIX3 ISA [Natoma/Triton II]
00:01.1 IDE interface: Intel Corporation 82371AB/EB/MB PIIX4 IDE (rev 01)
00:02.0 VGA compatible controller: VMware SVGA II Adapter
00:03.0 Ethernet controller: Intel Corporation 82540EM Gigabit Ethernet Controller (rev 02)
00:04.0 System peripheral: InnoTek Systemberatung GmbH VirtualBox Guest Service
00:05.0 Multimedia audio controller: Intel Corporation 82801AA AC'97 Audio Controller (rev 01)
00:06.0 USB controller: Apple Inc. KeyLargo/Intrepid USB
00:07.0 Bridge: Intel Corporation 82371AB/EB/MB PIIX4 ACPI (rev 08)
00:0b.0 USB controller: Intel Corporation 82801FB/FBM/FR/FW/FRW (ICH6 Family) USB2 EHCI Controller
00:0d.0 SATA controller: Intel Corporation 82801HM/HEM (ICH8M/ICH8M-E) SATA Controller [AHCI mode] (rev 02)

=== Пользователи ===
--- root ---
uid=0(root) gid=0(root) groups=0(root)
Группы: root
root             pts/0                                               Wed Dec  9 09:44:33 +0300 2026
Last password change                                    : Nov 20, 2026

--- nobody ---
uid=65534(nobody) gid=65534(nogroup) groups=65534(nogroup)
Группы: nogroup
nobody                                                               **Never logged in**
Last password change                                    : Sep 09, 2026

--- user ---
uid=1000(user) gid=1000(user) groups=1000(user),27(sudo),100(users)
Группы: user sudo users
user             tty2                                                Wed Dec  9 09:43:55 +0300 2026
Last password change                                    : Sep 09, 2026

--- sap-1 ---
uid=1001(sap-1) gid=1001(sap-1) groups=1001(sap-1),27(sudo),100(users)
Группы: sap-1 sudo users
sap-1            ssh      10.0.2.2                                   Wed Dec  9 09:44:27 +0300 2026
Last password change                                    : Nov 20, 2026

--- u1 ---
uid=1002(u1) gid=1002(u1) groups=1002(u1),100(users),1007(project)
Группы: u1 users project
u1                                                                   **Never logged in**
Last password change                                    : Nov 20, 2026

--- u2 ---
uid=1003(u2) gid=1003(u2) groups=1003(u2),100(users),1007(project)
Группы: u2 users project
u2                                                                   **Never logged in**
Last password change                                    : Nov 24, 2026

--- u3 ---
uid=1004(u3) gid=1004(u3) groups=1004(u3),100(users),1007(project)
Группы: u3 users project
u3                                                                   **Never logged in**
Last password change                                    : Nov 20, 2026

--- u4 ---
uid=1005(u4) gid=1005(u4) groups=1005(u4),100(users),1008(sec2readers)
Группы: u4 users sec2readers
u4                                                                   **Never logged in**
Last password change                                    : Nov 20, 2026

--- u5 ---
uid=1006(u5) gid=1006(u5) groups=1006(u5),100(users),1008(sec2readers)
Группы: u5 users sec2readers
u5                                                                   **Never logged in**
Last password change                                    : Nov 20, 2026


=== Параметры sshd ===
port 22
logingracetime 30
maxauthtries 2
permitrootlogin no
pubkeyauthentication yes
passwordauthentication no
--- Явно прописано в /etc/ssh/sshd_config: ---
Port 22
LoginGraceTime 30
PermitRootLogin no
MaxAuthTries 2
PubkeyAuthentication yes
PasswordAuthentication no

=== Топ-5 процессов по памяти ===
    PID    PPID USER     %MEM CMD
   1621    1452 user     13.7 /usr/bin/gnome-shell
   2100    1621 user      5.3 /usr/libexec/mutter-x11-frames
   1718    1587 user      4.3 /usr/libexec/evolution-data-server/evolution-alarm-notify
   1721    1587 user      4.0 /usr/bin/gnome-software --gapplication-service
   1070       1 root      4.0 /usr/libexec/packagekitd

=== Подозрительные учётные записи ===
Пользователи с пустым паролем:
  - dhcpcd
  - tss
  - dnsmasq
  - avahi
  - speech-dispatcher
  - usbmux
  - cups-pk-helper
  - geoclue
  - saned
  - rtkit
  - colord
  - Debian-gdm
Пользователи с UID 0 (кроме root):

=== Файлы с suid ===
/usr/bin/fusermount3
/usr/bin/su
/usr/bin/chsh
/usr/bin/umount
/usr/bin/gpasswd
/usr/bin/newgrp
/usr/bin/passwd
/usr/bin/mount
/usr/bin/ntfs-3g
/usr/bin/sudo
/usr/bin/pkexec
/usr/bin/chfn
/usr/sbin/pppd

=== Диски ===
ИМЯ        ОБЪЁМ      СЕКТОР,Б    СЕКТОРОВ       МОДЕЛЬ
sda        20G        512         41943040       VBOX HARDDISK
sdb        2G         512         4194304        VBOX HARDDISK
sdc        2G         512         4194304        VBOX HARDDISK
sdd        2G         512         4194304        VBOX HARDDISK
sde        2G         512         4194304        VBOX HARDDISK
sdf        2G         512         4194304        VBOX HARDDISK
sdg        2G         512         4194304        VBOX HARDDISK
sdh        2G         512         4194304        VBOX HARDDISK

=== Разделы ===
ИМЯ        РОДИТЕЛЬ   РАЗМЕР     ТАБЛИЦА    PARTUUID
sda1       sda        18.9G      dos        a34e692d-01
sda2       sda        1K         dos        a34e692d-02
sda5       sda        1.1G       dos        a34e692d-05
sdb1       sdb        2G         gpt        abb9188b-f840-4b7b-afbc-4c092b839016
sdc1       sdc        2G         gpt        676f6fe0-7419-4841-8c30-02130519daac
sdd1       sdd        2G         gpt        811c6555-13be-4b97-a56c-b8474c040166
sde1       sde        2G         gpt        77f0f767-ae96-4cd5-afea-b66308309ecd
sdf1       sdf        2G         gpt        e9ce5f9e-30e6-4404-98ca-35d563849c90
sdg1       sdg        2G         gpt        1d5012bd-06ab-4a0a-8332-369843ee8dc1
sdh1       sdh        2G         gpt        501a0fd8-eee4-4817-b9ab-a52bed97f66c

=== Файловые системы ===
УСТРОЙСТВО                        ТИП      UUID                                  МЕТКА      РАЗМЕР     ЗАНЯТО     ИСП%
/dev/sda1                         ext4     4190c182-92e5-431e-a72a-a87dfd2079ac  —        18.9G      7.2G       41%
/dev/sda5                         swap     9030d606-1609-40f2-a043-00d3875e1b0e  —        1.1G       0          0%
/dev/sdb1                         LVM2_member 3mXR2R-mhpr-4sWv-38TL-AJeK-dy7X-E16mtY —        2G         0          0%
/dev/mapper/gr03-lv_mirror        ext4     1ba4c89b-d6ea-43ff-8270-e5fd918818d1  —        1G         284K       1%
/dev/mapper/gr03-lv_mirror        ext4     1ba4c89b-d6ea-43ff-8270-e5fd918818d1  —        1G         284K       1%
/dev/sdc1                         LVM2_member Bice1f-CgLI-0Bda-zl7w-aV1P-1bCo-eCEWNH —        2G         0          0%
/dev/mapper/gr01-lv_linear        ext4     cd82a4de-479f-4b3f-80ff-9164fc2366bb  —        4G         804K       1%
/dev/sdd1                         LVM2_member kZlAYk-Lxfa-joW4-3WfA-dVRz-75f7-62ZVYl —        2G         0          0%
/dev/mapper/gr01-lv_linear        ext4     cd82a4de-479f-4b3f-80ff-9164fc2366bb  —        4G         804K       1%
/dev/sde1                         LVM2_member bLSYRL-m9pE-ZwxV-Ykas-TRwM-32R7-MJ13dp —        2G         0          0%
/dev/mapper/gr02-lv_stripe        ext4     65d846c0-56f1-451f-9d86-ccf63f34260a  —        4G         1.1M       1%
/dev/sdf1                         LVM2_member Rge78Y-DWNp-P5zL-5F1F-vk2r-kRMH-gDn0FY —        2G         0          0%
/dev/mapper/gr03-lv_mirror        ext4     1ba4c89b-d6ea-43ff-8270-e5fd918818d1  —        1G         284K       1%
/dev/mapper/gr03-lv_mirror        ext4     1ba4c89b-d6ea-43ff-8270-e5fd918818d1  —        1G         284K       1%
/dev/sdg1                         LVM2_member cTBFVZ-xhyq-6swu-km52-rAab-BUCy-oihrHR —        2G         0          0%
/dev/mapper/gr02-lv_stripe        ext4     65d846c0-56f1-451f-9d86-ccf63f34260a  —        4G         1.1M       1%
/dev/sdh1                         LVM2_member l9zYOS-d9et-M2Tc-HB5p-a6fj-Mo8h-Vc2McA —        2G         0          0%
/dev/mapper/gr01-lv_linear        ext4     cd82a4de-479f-4b3f-80ff-9164fc2366bb  —        4G         804K       1%

=== Точки монтирования ===
ИСТОЧНИК                          ТОЧКА                ТИП      ОПЦИИ
/dev/sda1                         /                    ext4     rw,relatime,errors=remount-ro
/dev/mapper/gr03-lv_mirror        /mnt/vol3            ext4     rw,relatime
/dev/mapper/gr02-lv_stripe        /mnt/vol2            ext4     rw,relatime,stripe=32
/dev/mapper/gr01-lv_linear        /mnt/vol1            ext4     rw,relatime

Сверка с /etc/fstab:
/dev/sda1                         /                    ext4     смонтировано
/dev/sda5                         none                 swap     swap активен
/dev/sr0                          /media/cdrom0        udf,iso9660 НЕТ СМОНТИРОВАННОЙ ФС
/dev/mapper/gr01-lv_linear        /mnt/vol1            ext4     смонтировано
/dev/mapper/gr02-lv_stripe        /mnt/vol2            ext4     смонтировано
/dev/mapper/gr03-lv_mirror        /mnt/vol3            ext4     смонтировано

=== LVM ===
Физические тома (PV):
PV                   VG         РАЗМЕР     СВОБОДНО
/dev/sdb1            gr03       <2.00g     1016.00m
/dev/sdc1            gr01       <2.00g     <1.99g
/dev/sdd1            gr01       <2.00g     0
/dev/sde1            gr02       <2.00g     0
/dev/sdf1            gr03       <2.00g     1016.00m
/dev/sdg1            gr02       <2.00g     0
/dev/sdh1            gr01       <2.00g     0

Группы томов (VG):
VG         PV   LV   РАЗМЕР     СВОБОДНО   PE
gr01       3    1    <5.99g     <1.99g     4.00m
gr02       2    1    3.99g      0          4.00m
gr03       2    1    3.99g      1.98g      4.00m

Логические тома (LV), включая служебные (-a):
VG         LV                   РАЗМЕР     ТИП        Cpy%   УСТРОЙСТВА
gr01       lv_linear            4.00g      linear     —    /dev/sdh1(0)
gr01       lv_linear            4.00g      linear     —    /dev/sdd1(0)
gr01       lv_linear            4.00g      linear     —    /dev/sdc1(0)
gr02       lv_stripe            3.99g      striped    —    /dev/sdg1(0),/dev/sde1(0)
gr03       lv_mirror            1.00g      raid1      100.00 lv_mirror_rimage_0(0),lv_mirror_rimage_1(0)
gr03       [lv_mirror_rimage_0] 1.00g      linear     —    /dev/sdf1(1)
gr03       [lv_mirror_rimage_1] 1.00g      linear     —    /dev/sdb1(1)
gr03       [lv_mirror_rmeta_0]  4.00m      linear     —    /dev/sdf1(0)
gr03       [lv_mirror_rmeta_1]  4.00m      linear     —    /dev/sdb1(0)

```

#### Проверка работы при отсутствии утилиты LVM

Для проверки обработки ситуации, когда утилита LVM недоступна, исполняемый файл `/usr/sbin/lvm` временно переименован. После повторного запуска сформирован отдельный отчёт `PASSPORT/inventory_nolvm.txt`. В его разделе LVM выведено сообщение «LVM не используется». Затем исходное имя утилиты восстановлено.

```text
root@linux:~# sudo mv /usr/sbin/lvm /usr/sbin/lvm.off
sudo ./script_passport_v4.sh -o PASSPORT/inventory_nolvm.txt
sudo mv /usr/sbin/lvm.off /usr/sbin/lvm
cat PASSPORT/inventory_nolvm.txt
Готово! Отчёт: PASSPORT/inventory_nolvm.txt
ОТЧЁТ ИНВЕНТАРИЗАЦИИ, формат v4
Дата: 2026-12-09 09:49:42

=== Информация о хосте ===
Wed Dec  9 09:49:40 MSK 2026
linux

=== Информация о пользователе ===
root
user     seat0        Dec  9 09:43
user     tty2         Dec  9 09:43
sap-1    sshd pts/0   Dec  9 09:44 (10.0.2.2)

=== Информация о каталоге ===
/root
total 156
drwxr-xr-x 4 root root   4096 Dec  9 09:49 PASSPORT
-rw------- 1 root root      0 Nov 24 23:37 nohup.out
-rwxrwxr-x 1 root root    121 Nov 24 22:15 script32
-rw-rw-r-- 1 root root 113529 Nov 24 23:43 script32.log
-rwxrwxr-x 1 root root   4736 Nov 25 00:00 script_passport_v3.sh
-rwxr-xr-x 1 root root  13187 Dec  9 09:40 script_passport_v4.sh
-r-xr-xr-x 1 root root   7048 Sep  9 22:07 vboxpostinstall.sh

=== Информация о ядре и ОС ===
6.12.107+deb13-amd64
x86_64
PRETTY_NAME="Debian GNU/Linux 13 (trixie)"

=== Информация о процессоре ===
CPU(s):                                  1
On-line CPU(s) list:                     0
Model name:                              11th Gen Intel(R) Core(TM) i3-1115G4 @ 3.00GHz
L1d cache:                               48 KiB (1 instance)
L1i cache:                               32 KiB (1 instance)
L2 cache:                                1.3 MiB (1 instance)
L3 cache:                                6 MiB (1 instance)
NUMA node0 CPU(s):                       0

=== Информация о памяти ===
               total        used        free      shared  buff/cache   available
Mem:           1.9Gi       910Mi       408Mi       6.2Mi       820Mi       1.0Gi
Swap:          1.1Gi          0B       1.1Gi

=== Информация о материнской плате ===
# dmidecode 3.6
Getting SMBIOS data from sysfs.
SMBIOS 2.5 present.

Handle 0x0008, DMI type 2, 15 bytes
Base Board Information
        Manufacturer: Oracle Corporation
        Product Name: VirtualBox
        Version: 1.2
        Serial Number: 0
        Asset Tag: Not Specified
        Features:
                Board is a hosting board
        Location In Chassis: Not Specified
        Chassis Handle: 0x0003
        Type: Motherboard
        Contained Object Handles: 0


=== Информация о BIOS ===
# dmidecode 3.6
Getting SMBIOS data from sysfs.
SMBIOS 2.5 present.

Handle 0x0000, DMI type 0, 24 bytes
BIOS Information
        Vendor: innotek GmbH
        Version: VirtualBox
        Release Date: 12/01/2006
        Address: 0xE0000
        Runtime Size: 128 kB
        ROM Size: 128 kB
        Characteristics:
                ISA is supported
                PCI is supported
                Boot from CD is supported
                Selectable boot is supported
                8042 keyboard services are supported (int 9h)
                CGA/mono video services are supported (int 10h)
                ACPI is supported
                Targeted content distribution is supported
        BIOS Revision: 0.1
        Firmware Revision: 0.1


=== Информация о PCI устройствах ===
00:00.0 Host bridge: Intel Corporation 440FX - 82441FX PMC [Natoma] (rev 02)
00:01.0 ISA bridge: Intel Corporation 82371SB PIIX3 ISA [Natoma/Triton II]
00:01.1 IDE interface: Intel Corporation 82371AB/EB/MB PIIX4 IDE (rev 01)
00:02.0 VGA compatible controller: VMware SVGA II Adapter
00:03.0 Ethernet controller: Intel Corporation 82540EM Gigabit Ethernet Controller (rev 02)
00:04.0 System peripheral: InnoTek Systemberatung GmbH VirtualBox Guest Service
00:05.0 Multimedia audio controller: Intel Corporation 82801AA AC'97 Audio Controller (rev 01)
00:06.0 USB controller: Apple Inc. KeyLargo/Intrepid USB
00:07.0 Bridge: Intel Corporation 82371AB/EB/MB PIIX4 ACPI (rev 08)
00:0b.0 USB controller: Intel Corporation 82801FB/FBM/FR/FW/FRW (ICH6 Family) USB2 EHCI Controller
00:0d.0 SATA controller: Intel Corporation 82801HM/HEM (ICH8M/ICH8M-E) SATA Controller [AHCI mode] (rev 02)

=== Пользователи ===
--- root ---
uid=0(root) gid=0(root) groups=0(root)
Группы: root
root             pts/0                                               Wed Dec  9 09:44:33 +0300 2026
Last password change                                    : Nov 20, 2026

--- nobody ---
uid=65534(nobody) gid=65534(nogroup) groups=65534(nogroup)
Группы: nogroup
nobody                                                               **Never logged in**
Last password change                                    : Sep 09, 2026

--- user ---
uid=1000(user) gid=1000(user) groups=1000(user),27(sudo),100(users)
Группы: user sudo users
user             tty2                                                Wed Dec  9 09:43:55 +0300 2026
Last password change                                    : Sep 09, 2026

--- sap-1 ---
uid=1001(sap-1) gid=1001(sap-1) groups=1001(sap-1),27(sudo),100(users)
Группы: sap-1 sudo users
sap-1            ssh      10.0.2.2                                   Wed Dec  9 09:44:27 +0300 2026
Last password change                                    : Nov 20, 2026

--- u1 ---
uid=1002(u1) gid=1002(u1) groups=1002(u1),100(users),1007(project)
Группы: u1 users project
u1                                                                   **Never logged in**
Last password change                                    : Nov 20, 2026

--- u2 ---
uid=1003(u2) gid=1003(u2) groups=1003(u2),100(users),1007(project)
Группы: u2 users project
u2                                                                   **Never logged in**
Last password change                                    : Nov 24, 2026

--- u3 ---
uid=1004(u3) gid=1004(u3) groups=1004(u3),100(users),1007(project)
Группы: u3 users project
u3                                                                   **Never logged in**
Last password change                                    : Nov 20, 2026

--- u4 ---
uid=1005(u4) gid=1005(u4) groups=1005(u4),100(users),1008(sec2readers)
Группы: u4 users sec2readers
u4                                                                   **Never logged in**
Last password change                                    : Nov 20, 2026

--- u5 ---
uid=1006(u5) gid=1006(u5) groups=1006(u5),100(users),1008(sec2readers)
Группы: u5 users sec2readers
u5                                                                   **Never logged in**
Last password change                                    : Nov 20, 2026


=== Параметры sshd ===
port 22
logingracetime 30
maxauthtries 2
permitrootlogin no
pubkeyauthentication yes
passwordauthentication no
--- Явно прописано в /etc/ssh/sshd_config: ---
Port 22
LoginGraceTime 30
PermitRootLogin no
MaxAuthTries 2
PubkeyAuthentication yes
PasswordAuthentication no

=== Топ-5 процессов по памяти ===
    PID    PPID USER     %MEM CMD
   1621    1452 user     14.0 /usr/bin/gnome-shell
   1721    1587 user      5.8 /usr/bin/gnome-software --gapplication-service
   2100    1621 user      5.3 /usr/libexec/mutter-x11-frames
   1718    1587 user      4.3 /usr/libexec/evolution-data-server/evolution-alarm-notify
   2073    1452 user      3.8 /usr/libexec/gsd-xsettings

=== Подозрительные учётные записи ===
Пользователи с пустым паролем:
  - dhcpcd
  - tss
  - dnsmasq
  - avahi
  - speech-dispatcher
  - usbmux
  - cups-pk-helper
  - geoclue
  - saned
  - rtkit
  - colord
  - Debian-gdm
Пользователи с UID 0 (кроме root):

=== Файлы с suid ===
/usr/bin/fusermount3
/usr/bin/su
/usr/bin/chsh
/usr/bin/umount
/usr/bin/gpasswd
/usr/bin/newgrp
/usr/bin/passwd
/usr/bin/mount
/usr/bin/ntfs-3g
/usr/bin/sudo
/usr/bin/pkexec
/usr/bin/chfn
/usr/sbin/pppd

=== Диски ===
ИМЯ        ОБЪЁМ      СЕКТОР,Б    СЕКТОРОВ       МОДЕЛЬ
sda        20G        512         41943040       VBOX HARDDISK
sdb        2G         512         4194304        VBOX HARDDISK
sdc        2G         512         4194304        VBOX HARDDISK
sdd        2G         512         4194304        VBOX HARDDISK
sde        2G         512         4194304        VBOX HARDDISK
sdf        2G         512         4194304        VBOX HARDDISK
sdg        2G         512         4194304        VBOX HARDDISK
sdh        2G         512         4194304        VBOX HARDDISK

=== Разделы ===
ИМЯ        РОДИТЕЛЬ   РАЗМЕР     ТАБЛИЦА    PARTUUID
sda1       sda        18.9G      dos        a34e692d-01
sda2       sda        1K         dos        a34e692d-02
sda5       sda        1.1G       dos        a34e692d-05
sdb1       sdb        2G         gpt        abb9188b-f840-4b7b-afbc-4c092b839016
sdc1       sdc        2G         gpt        676f6fe0-7419-4841-8c30-02130519daac
sdd1       sdd        2G         gpt        811c6555-13be-4b97-a56c-b8474c040166
sde1       sde        2G         gpt        77f0f767-ae96-4cd5-afea-b66308309ecd
sdf1       sdf        2G         gpt        e9ce5f9e-30e6-4404-98ca-35d563849c90
sdg1       sdg        2G         gpt        1d5012bd-06ab-4a0a-8332-369843ee8dc1
sdh1       sdh        2G         gpt        501a0fd8-eee4-4817-b9ab-a52bed97f66c

=== Файловые системы ===
УСТРОЙСТВО                        ТИП      UUID                                  МЕТКА      РАЗМЕР     ЗАНЯТО     ИСП%
/dev/sda1                         ext4     4190c182-92e5-431e-a72a-a87dfd2079ac  —        18.9G      7.2G       41%
/dev/sda5                         swap     9030d606-1609-40f2-a043-00d3875e1b0e  —        1.1G       0          0%
/dev/sdb1                         LVM2_member 3mXR2R-mhpr-4sWv-38TL-AJeK-dy7X-E16mtY —        2G         0          0%
/dev/mapper/gr03-lv_mirror        ext4     1ba4c89b-d6ea-43ff-8270-e5fd918818d1  —        1G         284K       1%
/dev/mapper/gr03-lv_mirror        ext4     1ba4c89b-d6ea-43ff-8270-e5fd918818d1  —        1G         284K       1%
/dev/sdc1                         LVM2_member Bice1f-CgLI-0Bda-zl7w-aV1P-1bCo-eCEWNH —        2G         0          0%
/dev/mapper/gr01-lv_linear        ext4     cd82a4de-479f-4b3f-80ff-9164fc2366bb  —        4G         804K       1%
/dev/sdd1                         LVM2_member kZlAYk-Lxfa-joW4-3WfA-dVRz-75f7-62ZVYl —        2G         0          0%
/dev/mapper/gr01-lv_linear        ext4     cd82a4de-479f-4b3f-80ff-9164fc2366bb  —        4G         804K       1%
/dev/sde1                         LVM2_member bLSYRL-m9pE-ZwxV-Ykas-TRwM-32R7-MJ13dp —        2G         0          0%
/dev/mapper/gr02-lv_stripe        ext4     65d846c0-56f1-451f-9d86-ccf63f34260a  —        4G         1.1M       1%
/dev/sdf1                         LVM2_member Rge78Y-DWNp-P5zL-5F1F-vk2r-kRMH-gDn0FY —        2G         0          0%
/dev/mapper/gr03-lv_mirror        ext4     1ba4c89b-d6ea-43ff-8270-e5fd918818d1  —        1G         284K       1%
/dev/mapper/gr03-lv_mirror        ext4     1ba4c89b-d6ea-43ff-8270-e5fd918818d1  —        1G         284K       1%
/dev/sdg1                         LVM2_member cTBFVZ-xhyq-6swu-km52-rAab-BUCy-oihrHR —        2G         0          0%
/dev/mapper/gr02-lv_stripe        ext4     65d846c0-56f1-451f-9d86-ccf63f34260a  —        4G         1.1M       1%
/dev/sdh1                         LVM2_member l9zYOS-d9et-M2Tc-HB5p-a6fj-Mo8h-Vc2McA —        2G         0          0%
/dev/mapper/gr01-lv_linear        ext4     cd82a4de-479f-4b3f-80ff-9164fc2366bb  —        4G         804K       1%

=== Точки монтирования ===
ИСТОЧНИК                          ТОЧКА                ТИП      ОПЦИИ
/dev/sda1                         /                    ext4     rw,relatime,errors=remount-ro
/dev/mapper/gr03-lv_mirror        /mnt/vol3            ext4     rw,relatime
/dev/mapper/gr02-lv_stripe        /mnt/vol2            ext4     rw,relatime,stripe=32
/dev/mapper/gr01-lv_linear        /mnt/vol1            ext4     rw,relatime

Сверка с /etc/fstab:
/dev/sda1                         /                    ext4     смонтировано
/dev/sda5                         none                 swap     swap активен
/dev/sr0                          /media/cdrom0        udf,iso9660 НЕТ СМОНТИРОВАННОЙ ФС
/dev/mapper/gr01-lv_linear        /mnt/vol1            ext4     смонтировано
/dev/mapper/gr02-lv_stripe        /mnt/vol2            ext4     смонтировано
/dev/mapper/gr03-lv_mirror        /mnt/vol3            ext4     смонтировано

=== LVM ===
LVM не используется

```

#### Проверка ограничения по привилегиям

Отдельно проверен запуск скрипта без прав root. Скрипт завершает работу с сообщением о необходимости привилегий root и кодом возврата `1`.

```text
sap-1@linux:~$ ./script_passport_v4.sh; echo "код возврата=$?"
ОШИБКА: Нужны права root. Запустите через sudo.
код возврата=1
```

#### Журнал запусков

Содержимое `PASSPORT/log/report.log` содержит записи о предыдущих запусках версии `v3`, а также о двух запусках `script_passport_v4.sh` с разными именами выходного файла. Для запусков v4 указан статус `ok`.

```text
root@linux:/home/sap-1# sudo cat /root/PASSPORT/log/report.log
Вт 24 ноя 2026 23:58:48 MSK - Запуск скрипта. Формат отчёта: v3. Файл: PASSPORT/inventory.txt
Скрипт был запущен: Вт 24 ноя 2026 23:58:48 MSK
Ср 25 ноя 2026 00:00:40 MSK - Запуск скрипта. Формат отчёта: v3. Файл: PASSPORT/inventory.txt
Скрипт был запущен: Ср 25 ноя 2026 00:00:40 MSK
Ср 25 ноя 2026 00:02:43 MSK - Запуск скрипта. Формат отчёта: v3. Файл: PASSPORT/inventory.txt
Скрипт был запущен: Ср 25 ноя 2026 00:02:43 MSK
2026-12-09 09:44:51 | user=root | host=linux | format=v4 | report=PASSPORT/inventory.txt | status=ok
Скрипт был запущен: Wed Dec  9 09:44:51 MSK 2026
2026-12-09 09:49:44 | user=root | host=linux | format=v4 | report=PASSPORT/inventory_nolvm.txt | status=ok
Скрипт был запущен: Wed Dec  9 09:49:44 MSK 2026
root@linux:/home/sap-1#
```

---

## Ответы на вопросы и задания

**1. Что такое inode? Какие поля он содержит в ext4?**

Inode — индексный дескриптор, структура метаданных файла: тип и права (`mode`), UID/GID, размер, времена `atime`/`mtime`/`ctime`/`crtime`, счётчик жёстких ссылок, флаги, ссылки на блоки данных (в ext4 — дерево экстентов), указатели на расширенные атрибуты. Имя файла хранится не в inode, а в записи каталога, которая связывает имя с номером inode. Число inode фиксируется при `mkfs` (в работе: 1240320), поэтому место может кончиться по inode раньше, чем по блокам (`df -i`).

**2. Что такое блок ФС и чем он отличается от сектора диска?**

Блок — минимальная единица выделения места файловой системой; в нашей ext4 `Block size = 4096` Б. Сектор — минимальная единица адресуемого обмена с блочным устройством; у `/dev/sdb` он 512 Б, всего 4194304 сектора. Один блок ФС = 8 секторов. Отсюда `Block count 262144 × 4096` Б = 1 ГиБ для раздела из Части 1.

**3. Как увеличили раздел в Части 3? Почему порядок важен?**

Команды: `umount` → `fdisk` (`p` — запомнить `Start=2048`; `d`; `n` с тем же первым сектором и концом диска; `N` на вопрос об удалении сигнатуры ext4; `w`) → `partx -u` → `e2fsck -f` → `resize2fs` → `mount`. В GPT меняются только границы раздела, данные не переносятся, поэтому критично сохранить начальный сектор и сигнатуру ФС. Порядок: сначала расширяем контейнер (раздел), иначе `resize2fs` не выйдет за его пределы; затем обязательная проверка ФС; после этого расширяем файловую систему на новое пространство.

**4. Почему в fstab UUID или имя LVM-тома, а не `/dev/sdX`? Зачем `nofail`?**

Имена `/dev/sdX` назначаются ядром в порядке обнаружения и меняются при добавлении/удалении диска или смене порта — это наблюдалось в Части 6. UUID ФС и пути `/dev/mapper/VG-LV` устойчивы, поэтому монтируется нужная файловая система. `nofail` позволяет системе продолжить загрузку при отсутствии или ошибке устройства: проблемный том просто не монтируется. Это позволило загрузиться после удаления диска зеркала.

**5. Различия линейного, чередующегося и зеркального томов при отказе одного диска.**

Линейный: экстенты идут подряд, объёмы PV складываются; отказ диска уничтожает часть данных, ФС становится неполной и обычно не монтируется, спасти можно лишь фрагменты. Чередующийся (`striped`, RAID 0): полосы поочерёдно записываются на все диски, скорость выше; отказ любого диска разрушает весь том, так как данные распределены по полосам. Зеркальный (`raid1`): две полные копии; отказ одного диска переводит том в `degraded`, данные остаются доступны, после замены диска избыточность восстанавливается.

**6. Можно ли расширить `lv_stripe` одним диском?**

Нет. Число полос задано при создании (`-i 2`), и расширение должно добавлять целые наборы полос: нужно добавить ещё 2 PV (`vgextend gr02 disk1 disk2`), тогда `lvextend -r` сможет распределить экстенты равномерно. Альтернатива — предварительно изменить раскладку/тип тома (`lvconvert`) либо добавить место как отдельный линейный сегмент, потеряв свойства чередования.

**7. Почему том расширяется без размонтирования, а раздел — нет?**

LVM дописывает новые экстенты в конец LV, существующие данные не перемещаются; device-mapper обновляет размер устройства на лету, а ext4 поддерживает online-resize (`lvextend -r` вызывает `resize2fs` на смонтированной ФС). При изменении таблицы разделов ядро не может перечитать её для занятого (смонтированного) устройства — новый размер не применится, а правка таблицы под активной ФС рискует повредить данные, поэтому требуется `umount`.

**8. Почему снапшота в 1 ГБ хватило для тома большего объёма? Что будет при заполнении?**

Снапшот хранит не копию тома, а только исходные версии блоков, изменённых после его создания (`copy-on-write`). За время опыта дописывались строки `date` — изменения составили килобайты, поэтому 1 ГБ с запасом хватило. Если область COW заполнится (`Data% = 100`), снапшот станет недействительным и будет отброшен, его данные потеряются; исходный том при этом продолжит работать. Нужно следить за `Data%` и при необходимости расширять снапшот (`lvextend`).

**9. Отличались ли файлы в снапшоте и оригинале?**

Да. Снапшот зафиксировал состояние `live.txt` на момент `lvcreate -s`, а в оригинал запись продолжалась каждые три секунды до `Ctrl+C`. `wc -l` показал разное число строк, `diff` — дополнительные строки в оригинале. Это демонстрирует сохранение состояния данных на момент создания снапшота.

**10. Почему зеркало не заменяет резервное копирование?**

Зеркало защищает только от отказа носителя: удаление файла, ошибка пользователя или приложения, повреждение ФС и действия вредоносного ПО мгновенно отражаются на обеих копиях. Нужны независимые во времени и месте копии (снапшот и выгрузка на другой носитель/хост), версионность и регулярная проверка восстановления.

**11. Как скрипт определяет отсутствие LVM и как ведёт себя без root?**

Функция `have_tool` мягко проверяет наличие `pvs`/`vgs`/`lvs`; если утилит нет или их вывод пуст (нет ни одного PV/VG/LV), в раздел пишется строка «LVM не используется», ошибки не возникает. Без прав root `check_privileges` завершает работу сообщением и ненулевым кодом ещё до создания временных файлов и отчёта. Это необходимо, потому что `blkid`, `blockdev` и `pvs` без root могут возвращать неполные данные.

**12. LVM и программный RAID `mdadm`.**

`mdadm` — классический программный RAID (0/1/5/6/10) из дисков/разделов, ориентированный на отказоустойчивость и производительность; зрелые уровни RAID5/6 могут содержать загрузочную систему. LVM — менеджер томов: пулы места, гибкое изменение размеров, снапшоты, thin-provisioning и кэш; его RAID-типы используют тот же код dm-raid ядра. Практический выбор: `mdadm` — для массива, где важны надёжность и скорость; LVM поверх него — для гибкости томов; чистый LVM — когда нужны гибкие тома и снапшоты без сложных уровней RAID. Для RAID5/6 предпочтительнее `mdadm`.
