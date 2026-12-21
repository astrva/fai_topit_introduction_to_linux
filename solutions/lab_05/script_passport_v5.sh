#!/bin/bash
die() {
echo "ОШИБКА: $1" >&2
exit 1
}
usage() {
echo "Использование: $0 [-o путь_к_отчёту] [-h]"
echo "По умолчанию: PASSPORT/inventory.txt"
echo "Формат отчёта: v5. Требуются права root."
exit 0
}
check_privileges() {
if [ "$EUID" -ne 0 ]; then
die "Нужны права root. Запустите через sudo."
fi
}
check_tool() {
if ! command -v $1 >/dev/null; then
echo "ВНИМАНИЕ: $1 не найден. Установите: sudo apt install $2" >&2
fi
}
have_tool() { command -v "$1" >/dev/null 2>&1; }
write_section() {
echo "=== $1 ===" >> $REPORT_FILE
if [ -n "$2" ] && [ -s "$2" ]; then
cat $2 >> $REPORT_FILE
else
echo "—" >> $REPORT_FILE
fi
echo "" >> $REPORT_FILE
}
log_run() {
mkdir -p PASSPORT/log || die "недоступен каталог PASSPORT/log"
echo "$(date '+%F %T') | user=$(id -un) | host=$(hostname) | format=v5 | report=$REPORT_FILE | status=${1:-ok}" >> PASSPORT/log/report.log
}
cleanup() {
find PASSPORT -maxdepth 2 -name "*.tmp" -type f -delete 2>/dev/null
find PASSPORT/tmp -maxdepth 1 -name "*.raw" -type f -delete 2>/dev/null
find PASSPORT/tmp -maxdepth 1 -name "sec_*.txt" -type f -delete 2>/dev/null
return 0
}
trap cleanup EXIT
trap 'cleanup; exit 130' INT
trap 'cleanup; exit 143' TERM
REPORT_FILE="PASSPORT/inventory.txt"
if [ "$1" = "-h" ]; then usage; fi
if [ "$1" = "-o" ] && [ -n "$2" ]; then
REPORT_FILE="$2"
shift 2
elif [ -n "$1" ] && [ "$1" != "-o" ]; then
REPORT_FILE="$1"
fi
check_privileges
mkdir -p PASSPORT/tmp
mkdir -p PASSPORT/log
mkdir -p -- "$(dirname -- "$REPORT_FILE")" || die "нет доступа на запись: $REPORT_FILE"
: > "$REPORT_FILE" || die "нет доступа на запись: $REPORT_FILE"
export LC_ALL=C
pair_val() {
local line="$1" key="$2"
if [[ $line =~ (^|[[:space:]])${key}=\"([^\"]*)\" ]]; then
printf '%s' "${BASH_REMATCH[2]}"
fi
}
dash() { if [ -n "${1:-}" ]; then printf '%s' "$1"; else printf '—'; fi; }
trim() {
local s="${1:-}"
s="${s#"${s%%[![:space:]]*}"}"
s="${s%"${s##*[![:space:]]}"}"
printf '%s' "$s"
}
devpath() {
case "$2" in
lvm|crypt|dm-*|raid*) printf '/dev/mapper/%s' "$1" ;;
*)                    printf '/dev/%s' "$1" ;;
esac
}
align() { if have_tool column; then LC_ALL=C.UTF-8 column -t -s $'\t'; else cat; fi; }
date > PASSPORT/tmp/host.tmp
hostname >> PASSPORT/tmp/host.tmp
whoami > PASSPORT/tmp/user.tmp
who >> PASSPORT/tmp/user.tmp
pwd > PASSPORT/tmp/dr.tmp
ls -l >> PASSPORT/tmp/dr.tmp
uname -r > PASSPORT/tmp/kernel.tmp
uname -m >> PASSPORT/tmp/kernel.tmp
grep PRETTY_NAME /etc/os-release >> PASSPORT/tmp/kernel.tmp
lscpu | grep -E 'Model name|MHz|CPU\(s\)|cache' > PASSPORT/tmp/cpu.tmp
free -h > PASSPORT/tmp/mem.tmp
dmidecode -t baseboard > PASSPORT/tmp/board.tmp 2>/dev/null
dmidecode -t bios > PASSPORT/tmp/bios.tmp 2>/dev/null
lspci > PASSPORT/tmp/pci.tmp 2>/dev/null
> PASSPORT/tmp/users.tmp
for user in $(getent passwd | awk -F: '$1=="root" || $3>=1000 {print $1}'); do
echo "--- $user ---" >> PASSPORT/tmp/users.tmp
id $user >> PASSPORT/tmp/users.tmp
echo "Группы: $(id -nG $user)" >> PASSPORT/tmp/users.tmp
check_tool lastlog2 lastlog2
lastlog2 -u $user 2>/dev/null | tail -1 >> PASSPORT/tmp/users.tmp
LC_ALL=C chage -l $user 2>/dev/null | grep "Last password change" >> PASSPORT/tmp/users.tmp
echo "" >> PASSPORT/tmp/users.tmp
done
check_tool sshd openssh-server
sshd -T 2>/dev/null | grep -E '^(permitrootlogin|port|logingracetime|maxauthtries|passwordauthentication|pubkeyauthentication) ' > PASSPORT/tmp/sshd.tmp
echo "--- Явно прописано в /etc/ssh/sshd_config: ---" >> PASSPORT/tmp/sshd.tmp
grep -E '^(PermitRootLogin|Port|LoginGraceTime|MaxAuthTries|PasswordAuthentication|PubkeyAuthentication)' /etc/ssh/sshd_config >> PASSPORT/tmp/sshd.tmp 2>/dev/null
ps -eo pid,ppid,user,%mem,cmd --sort=-%mem | head -n 6 > PASSPORT/tmp/top5.tmp
echo "Пользователи с пустым паролем:" > PASSPORT/tmp/suspects.tmp
awk -F: '($2=="" || $2=="!") {print "  - "$1}' /etc/shadow >> PASSPORT/tmp/suspects.tmp
echo "Пользователи с UID 0 (кроме root):" >> PASSPORT/tmp/suspects.tmp
getent passwd | awk -F: '$3==0 && $1!="root" {print "  - "$1}' >> PASSPORT/tmp/suspects.tmp
find /usr/bin /usr/sbin -perm -4000 -type f 2>/dev/null > PASSPORT/tmp/suid.tmp
lsblk -dn -e7 -P -o NAME,TYPE,SIZE,MODEL > PASSPORT/tmp/disks.raw || die "lsblk не отработал"
lsblk -P -e7 -o NAME,TYPE,SIZE,PKNAME,PTTYPE,PARTUUID,FSTYPE,UUID,LABEL > PASSPORT/tmp/tree.raw
df -hT                                  > PASSPORT/tmp/df.raw
findmnt -rn -o SOURCE,TARGET,FSTYPE,OPTIONS > PASSPORT/tmp/mounts.raw
grep -vE '^[[:space:]]*(#|$)' /etc/fstab > PASSPORT/tmp/fstab.raw || :
: > PASSPORT/tmp/pvs.raw; : > PASSPORT/tmp/vgs.raw; : > PASSPORT/tmp/lvs.raw
if have_tool pvs && have_tool vgs && have_tool lvs; then
pvs --noheadings --separator '|' \
-o pv_name,vg_name,pv_size,pv_free > PASSPORT/tmp/pvs.raw 2>/dev/null || :
vgs --noheadings --separator '|' \
-o vg_name,pv_count,lv_count,vg_size,vg_free,vg_extent_size > PASSPORT/tmp/vgs.raw 2>/dev/null || :
lvs -a --noheadings --separator '|' \
-o vg_name,lv_name,lv_size,segtype,copy_percent,devices > PASSPORT/tmp/lvs.raw 2>/dev/null || :
fi
echo absent > PASSPORT/tmp/docker_state.tmp
: > PASSPORT/tmp/docker_client.tmp; : > PASSPORT/tmp/docker_server.tmp
: > PASSPORT/tmp/docker_images.tmp; : > PASSPORT/tmp/docker_ps.tmp
: > PASSPORT/tmp/docker_service.tmp
if have_tool docker; then
if [ "$(systemctl is-active docker 2>/dev/null)" = "active" ]; then
echo active > PASSPORT/tmp/docker_state.tmp
check_tool column bsdextrautils
docker version --format '{{.Client.Version}}' > PASSPORT/tmp/docker_client.tmp 2>/dev/null || :
docker version --format '{{.Server.Version}}' > PASSPORT/tmp/docker_server.tmp 2>/dev/null || :
docker images --format '{{.Repository}}\t{{.Tag}}\t{{.ID}}\t{{.Size}}' > PASSPORT/tmp/docker_images.tmp 2>/dev/null || :
docker ps --format '{{.ID}}\t{{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}' > PASSPORT/tmp/docker_ps.tmp 2>/dev/null || :
else
echo inactive > PASSPORT/tmp/docker_state.tmp
systemctl is-active docker > PASSPORT/tmp/docker_service.tmp 2>/dev/null || :
fi
fi
{
echo "ОТЧЁТ ИНВЕНТАРИЗАЦИИ, формат v5"
echo "Дата: $(date '+%F %T')"
echo ""
} > "$REPORT_FILE"
echo "=== Информация о хосте ===" >> "$REPORT_FILE"
cat PASSPORT/tmp/host.tmp >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"
echo "=== Информация о пользователе ===" >> "$REPORT_FILE"
cat PASSPORT/tmp/user.tmp >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"
echo "=== Информация о каталоге ===" >> "$REPORT_FILE"
cat PASSPORT/tmp/dr.tmp >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"
echo "=== Информация о ядре и ОС ===" >> "$REPORT_FILE"
cat PASSPORT/tmp/kernel.tmp >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"
echo "=== Информация о процессоре ===" >> "$REPORT_FILE"
cat PASSPORT/tmp/cpu.tmp >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"
echo "=== Информация о памяти ===" >> "$REPORT_FILE"
cat PASSPORT/tmp/mem.tmp >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"
echo "=== Информация о материнской плате ===" >> "$REPORT_FILE"
cat PASSPORT/tmp/board.tmp >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"
echo "=== Информация о BIOS ===" >> "$REPORT_FILE"
cat PASSPORT/tmp/bios.tmp >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"
echo "=== Информация о PCI устройствах ===" >> "$REPORT_FILE"
cat PASSPORT/tmp/pci.tmp >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"
write_section "Пользователи" PASSPORT/tmp/users.tmp
write_section "Параметры sshd" PASSPORT/tmp/sshd.tmp
write_section "Топ-5 процессов по памяти" PASSPORT/tmp/top5.tmp
write_section "Подозрительные учётные записи" PASSPORT/tmp/suspects.tmp
write_section "Файлы с suid" PASSPORT/tmp/suid.tmp
{
echo "ИМЯ        ОБЪЁМ      СЕКТОР,Б    СЕКТОРОВ       МОДЕЛЬ"
while IFS= read -r line; do
type=$(pair_val "$line" TYPE); [ "$type" = "disk" ] || continue
name=$(pair_val "$line" NAME)
size=$(pair_val "$line" SIZE)
model=$(pair_val "$line" MODEL)
ss=$(blockdev --getss "/dev/$name" 2>/dev/null) || ss=""
sz=$(blockdev --getsz "/dev/$name" 2>/dev/null) || sz=""
printf '%-10s %-10s %-11s %-14s %s
' \
"$name" "$(dash "$size")" "$(dash "$ss")" "$(dash "$sz")" "$(dash "$model")"
done < PASSPORT/tmp/disks.raw
} > PASSPORT/tmp/sec_disks.txt
{
echo "ИМЯ        РОДИТЕЛЬ   РАЗМЕР     ТАБЛИЦА    PARTUUID"
while IFS= read -r line; do
type=$(pair_val "$line" TYPE); [ "$type" = "part" ] || continue
name=$(pair_val "$line" NAME)
pk=$(pair_val "$line" PKNAME)
size=$(pair_val "$line" SIZE)
pt=""
if [ -n "$pk" ]; then
pt=$(lsblk -dno PTTYPE "/dev/$pk" 2>/dev/null | tr -d '[:space:]')
fi
pu=$(pair_val "$line" PARTUUID)
[ -n "$pu" ] || pu=$(blkid -s PARTUUID -o value "/dev/$name" 2>/dev/null) || pu=""
printf '%-10s %-10s %-10s %-10s %s
' \
"$name" "$(dash "$pk")" "$(dash "$size")" "$(dash "$pt")" "$(dash "$pu")"
done < PASSPORT/tmp/tree.raw
} > PASSPORT/tmp/sec_parts.txt
{
echo "УСТРОЙСТВО                        ТИП      UUID                                  МЕТКА      РАЗМЕР     ЗАНЯТО     ИСП%"
while IFS= read -r line; do
fst=$(pair_val "$line" FSTYPE); [ -n "$fst" ] || continue
name=$(pair_val "$line" NAME); type=$(pair_val "$line" TYPE)
dev=$(devpath "$name" "$type")
uuid=$(pair_val "$line" UUID)
[ -n "$uuid" ] || uuid=$(blkid -s UUID -o value "$dev" 2>/dev/null) || uuid=""
label=$(pair_val "$line" LABEL)
[ -n "$label" ] || label=$(blkid -s LABEL -o value "$dev" 2>/dev/null) || label=""
size=$(pair_val "$line" SIZE)
used=""; pcent=""
if df -h --output=used,pcent "$dev" >/dev/null 2>&1; then
read -r used pcent < <(df -h --output=used,pcent "$dev" 2>/dev/null | tail -n 1)
fi
printf '%-33s %-8s %-37s %-10s %-10s %-10s %s
' \
"$dev" "$fst" "$(dash "$uuid")" "$(dash "$label")" \
"$(dash "$size")" "$(dash "$used")" "$(dash "$pcent")"
done < PASSPORT/tmp/tree.raw
} > PASSPORT/tmp/sec_fs.txt
{
echo "ИСТОЧНИК                          ТОЧКА                ТИП      ОПЦИИ"
while read -r src tgt fst opts; do
case "$src" in /dev/*) ;; *) continue ;; esac
printf '%-33s %-20s %-8s %s
' "$src" "$tgt" "$fst" "$opts"
done < PASSPORT/tmp/mounts.raw
echo ""
echo "Сверка с /etc/fstab:"
if [ ! -s PASSPORT/tmp/fstab.raw ]; then
echo "Записей в /etc/fstab нет"
else
while read -r spec mp ftype o dump pass; do
[ -n "${spec:-}" ] || continue
case "$spec" in
UUID=*)  dev=$(blkid -U "${spec#UUID=}"  2>/dev/null) || dev="" ;;
LABEL=*) dev=$(blkid -L "${spec#LABEL=}" 2>/dev/null) || dev="" ;;
*)       dev="$spec" ;;
esac
if [ "$ftype" = "swap" ]; then
if [ -n "$dev" ] && swapon --show=NAME --noheadings 2>/dev/null | grep -qx -- "$dev"; then
st="swap активен"
else
st="swap НЕ АКТИВЕН"
fi
elif [ -n "$mp" ] && awk -v m="$mp" '$2==m{f=1} END{exit !f}' PASSPORT/tmp/mounts.raw; then
st="смонтировано"
else
st="НЕТ СМОНТИРОВАННОЙ ФС"
fi
printf '%-33s %-20s %-8s %s
' \
"$(dash "$dev")" "$(dash "$mp")" "$(dash "$ftype")" "$st"
done < PASSPORT/tmp/fstab.raw
fi
} > PASSPORT/tmp/sec_mounts.txt
{
if ! have_tool pvs || ! have_tool vgs || ! have_tool lvs \
|| { [ ! -s PASSPORT/tmp/pvs.raw ] && [ ! -s PASSPORT/tmp/vgs.raw ] && [ ! -s PASSPORT/tmp/lvs.raw ]; }; then
echo "LVM не используется"
else
echo "Физические тома (PV):"
echo "PV                   VG         РАЗМЕР     СВОБОДНО"
while IFS='|' read -r a b c d; do
printf '%-20s %-10s %-10s %s
' \
"$(trim "$a")" "$(dash "$(trim "$b")")" "$(trim "$c")" "$(trim "$d")"
done < PASSPORT/tmp/pvs.raw
echo ""
echo "Группы томов (VG):"
echo "VG         PV   LV   РАЗМЕР     СВОБОДНО   PE"
while IFS='|' read -r a b c d e f; do
printf '%-10s %-4s %-4s %-10s %-10s %s
' \
"$(trim "$a")" "$(trim "$b")" "$(trim "$c")" \
"$(trim "$d")" "$(trim "$e")" "$(trim "$f")"
done < PASSPORT/tmp/vgs.raw
echo ""
echo "Логические тома (LV), включая служебные (-a):"
echo "VG         LV                   РАЗМЕР     ТИП        Cpy%   УСТРОЙСТВА"
while IFS='|' read -r a b c d e f; do
printf '%-10s %-20s %-10s %-10s %-6s %s
' \
"$(trim "$a")" "$(trim "$b")" "$(trim "$c")" \
"$(dash "$(trim "$d")")" "$(dash "$(trim "$e")")" "$(dash "$(trim "$f")")"
done < PASSPORT/tmp/lvs.raw
fi
} > PASSPORT/tmp/sec_lvm.txt
{
state=$(cat PASSPORT/tmp/docker_state.tmp)
if [ "$state" = "absent" ]; then
echo "Docker не установлен"
elif [ "$state" = "inactive" ]; then
echo "Docker установлен, служба не запущена"
printf 'Состояние службы docker: %s
' "$(dash "$(trim "$(cat PASSPORT/tmp/docker_service.tmp)")")"
else
echo "Служба docker: active"
echo ""
echo "Версии:"
printf '  Клиент: %s
' "$(dash "$(cat PASSPORT/tmp/docker_client.tmp)")"
printf '  Сервер: %s
' "$(dash "$(cat PASSPORT/tmp/docker_server.tmp)")"
echo ""
echo "Образы:"
if [ -s PASSPORT/tmp/docker_images.tmp ]; then
{ printf 'РЕПОЗИТОРИЙ\tТЕГ\tID\tРАЗМЕР\n'; cat PASSPORT/tmp/docker_images.tmp; } | align
else
echo "Образов нет"
fi
echo ""
echo "Запущенные контейнеры:"
if [ -s PASSPORT/tmp/docker_ps.tmp ]; then
{ printf 'ID\tИМЯ\tОБРАЗ\tСТАТУС\tПОРТЫ\n'; cat PASSPORT/tmp/docker_ps.tmp; } | align
else
echo "Запущенных контейнеров нет"
fi
fi
} > PASSPORT/tmp/sec_docker.txt
write_section "Диски"              PASSPORT/tmp/sec_disks.txt
write_section "Разделы"            PASSPORT/tmp/sec_parts.txt
write_section "Файловые системы"   PASSPORT/tmp/sec_fs.txt
write_section "Точки монтирования" PASSPORT/tmp/sec_mounts.txt
write_section "LVM"                PASSPORT/tmp/sec_lvm.txt
write_section "Docker"             PASSPORT/tmp/sec_docker.txt
log_run ok
echo "Скрипт был запущен: $(date)" >> PASSPORT/log/report.log
echo "Готово! Отчёт: $REPORT_FILE"
