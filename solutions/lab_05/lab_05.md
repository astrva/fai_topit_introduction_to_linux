# Министерство науки и высшего образования Российской Федерации

**ФЕДЕРАЛЬНОЕ ГОСУДАРСТВЕННОЕ АВТОНОМНОЕ ОБРАЗОВАТЕЛЬНОЕ УЧРЕЖДЕНИЕ ВЫСШЕГО ОБРАЗОВАНИЯ**

**«НАЦИОНАЛЬНЫЙ ИССЛЕДОВАТЕЛЬСКИЙ УНИВЕРСИТЕТ ИТМО»**  
(Университет ИТМО)

Факультет: Прикладной информатики  
Образовательная программа: Автоматизация разработки и управления информационными системами  
Направление подготовки (специальность): 11.03.02

---

# ПРАКТИЧЕСКАЯ РАБОТА № 5

**По дисциплине:** «Введение в OC Linux»  
**Тема:** Основы контейнеризации в Linux: Docker
**Выполнил:** Стрельцова А.П.  
**Проверил:** ____________________  
**Дата:** ____________________

Санкт-Петербург, 2026

---

# Ход работы

## Артефакты выполнения

### Часть 1. Установка и проверка Docker

#### Проверка работы Docker запуском тестового контейнера

Выполнена команда `docker run hello-world`. При первом запуске Docker загрузил образ из Docker Hub, создал контейнер, выполнил тестовую программу и вывел сообщение об успешной работе.


```text
root@linux:~# docker run hello-world
Unable to find image 'hello-world:latest' locally
latest: Pulling from library/hello-world
4f55086f7dd0: Pull complete
d5e71e642bf5: Download complete
Digest: sha256:8c1bdbe92e92a6c632bd8ece95b3547a40c7607df1e44fd91f649a030a4abdd1
Status: Downloaded newer image for hello-world:latest

Hello from Docker!
This message shows that your installation appears to be working correctly.

To generate this message, Docker took the following steps:
 1. The Docker client contacted the Docker daemon.
 2. The Docker daemon pulled the "hello-world" image from the Docker Hub.
    (amd64)
 3. The Docker daemon created a new container from that image which runs the
    executable that produces the output you are currently reading.
 4. The Docker daemon streamed that output to the Docker client, which sent it
    to your terminal.

To try something more ambitious, you can run an Ubuntu container with:
 $ docker run -it ubuntu bash

Share images, automate workflows, and more with a free Docker ID:
 https://hub.docker.com/

For more examples and ideas, visit:
 https://docs.docker.com/get-started/

root@linux:~#
```

#### Объяснение последовательности запуска

1. Обращение клиента к демону. Строка `Unable to find image 'hello-world:latest' locally` означает, что клиент `docker` отправил запрос демону `dockerd` через сокет `/var/run/docker.sock`, а демон не нашёл образ `hello-world` в локальном хранилище.
2. Загрузка образа из реестра. Строки `Pulling from library/hello-world`, `Pull complete` и `Status: Downloaded newer image` — демон скачал образ с Docker Hub. `Digest: sha256:...` — хеш содержимого образа (манифеста), по нему проверяется целостность и однозначно идентифицируется версия образа.
3. Создание контейнера. Демон создал контейнер из образа: неизменяемые слои образа (только для чтения) плюс собственный тонкий изменяемый слой контейнера, и запустил в нём исполняемый файл образа.
4. Передача вывода. Программа напечатала текст `Hello from Docker!`; демон передал этот вывод клиенту, а клиент вывел его в терминал.
5. Завершение контейнера. Программа отработала и завершилась с кодом 0, контейнер перешёл в состояние `Exited (0)`. Контейнер при этом не удаляется (ключ `--rm` не использовался), его видно в `docker ps -a`.

#### Проверка версий клиента и сервера, общей информации о Docker

Командами `docker version` и `docker system info` получены версии Docker Engine, сведения о драйвере хранения, количестве образов и контейнеров, а также параметры среды.


```text
root@linux:~# docker version
docker system info
Client: Docker Engine - Community
 Version:           29.10.2
 API version:       1.57
 Go version:        go1.27.5
 Git commit:        57d3ebd
 Built:             Thu Dec 10 20:26:19 2026
 OS/Arch:           linux/amd64
 Context:           default

Server: Docker Engine - Community
 Engine:
  Version:          29.10.2
  API version:      1.57 (minimum version 1.40)
  Go version:       go1.27.5
  Git commit:       d47b472
  Built:            Thu Dec 10 20:26:11 2026
  OS/Arch:          linux/amd64
  Experimental:     false
 containerd:
  Version:          v2.4.3
  GitCommit:        4c315d1b6e22360ebab31214e9e4302f503988df
 runc:
  Version:          1.5.3
  GitCommit:        v1.5.3-0-g46365c62
 docker-init:
  Version:          0.19.0
  GitCommit:        de40ad0
Client: Docker Engine - Community
 Version:    29.10.2
 Context:    default
 Debug Mode: false
 Plugins:
  buildx: Docker Buildx (Docker Inc.)
    Version:  v0.39.1
    Path:     /usr/libexec/docker/cli-plugins/docker-buildx
  compose: Docker Compose (Docker Inc.)
    Version:  v5.8.1
    Path:     /usr/libexec/docker/cli-plugins/docker-compose

Server:
 Containers: 1
  Running: 0
  Paused: 0
  Stopped: 1
 Images: 1
 Server Version: 29.10.2
 Storage Driver: overlayfs
  driver-type: io.containerd.snapshotter.v1
 Logging Driver: json-file
 Cgroup Driver: systemd
 Cgroup Version: 2
 Plugins:
  Volume: local
  Network: bridge host ipvlan macvlan null overlay
  Log: awslogs fluentd gcplogs gelf journald json-file local splunk syslog
 CDI spec directories:
  /etc/cdi
  /var/run/cdi
 Swarm: inactive
 Runtimes: io.containerd.runc.v2 runc
 Default Runtime: runc
 Init Binary: docker-init
 containerd version: 4c315d1b6e22360ebab31214e9e4302f503988df
 runc version: v1.5.3-0-g46365c62
 init version: de40ad0
 Security Options:
  apparmor
   Profile: default
  seccomp
   Profile: builtin
  cgroupns
 Kernel Version: 6.12.107+deb13-amd64
 Operating System: Debian GNU/Linux 13 (trixie)
 OSType: linux
 Architecture: x86_64
 CPUs: 1
 Total Memory: 1.928GiB
 Name: linux
 ID: 60081639-fa31-4d9c-99da-bca20a3fda36
 Docker Root Dir: /var/lib/docker
 Debug Mode: false
 Experimental: false
 Insecure Registries:
  127.0.0.0/8
  ::1/128
 Live Restore Enabled: false
 Firewall Backend: iptables
  EnableUserlandProxy: true
  UserlandProxyPath: /usr/bin/docker-proxy

root@linux:~# docker system info | grep -E 'Server Version|Storage Driver|Images|Containers|Cgroup'
 Containers: 1
 Images: 1
 Server Version: 29.10.2
 Storage Driver: overlayfs
 Cgroup Driver: systemd
 Cgroup Version: 2
```

### Часть 2. Первые контейнеры

#### Создание, запуск и остановка контейнера

Контейнер `web1` создан из образа nginx. Его состояния проверены командами `docker ps` и `docker ps -a` до запуска, во время работы и после остановки.


```text
root@linux:~# docker create --name web1 nginx
docker ps
docker ps -a
8b2fb6b7b275f0adca8ef56544c860eede019ffd9f4ad912198b7cf268909696
CONTAINER ID   IMAGE     COMMAND   CREATED   STATUS    PORTS     NAMES
CONTAINER ID   IMAGE         COMMAND                  CREATED                  STATUS                      PORTS     NAMES
8b2fb6b7b275   nginx         "/docker-entrypoint.…"   Less than a second ago   Created                               web1
14a7fa7f91d6   hello-world   "/hello"                 20 minutes ago           Exited (0) 20 minutes ago             elegant_davinci
root@linux:~# docker start web1
docker ps
web1
CONTAINER ID   IMAGE     COMMAND                  CREATED          STATUS        PORTS     NAMES
8b2fb6b7b275   nginx     "/docker-entrypoint.…"   44 seconds ago   Up 1 second   80/tcp    web1
root@linux:~# docker stop web1
docker ps -a
web1
CONTAINER ID   IMAGE         COMMAND                  CREATED              STATUS                              PORTS     NAMES
8b2fb6b7b275   nginx         "/docker-entrypoint.…"   About a minute ago   Exited (0) Less than a second ago             web1
14a7fa7f91d6   hello-world   "/hello"                 21 minutes ago       Exited (0) 21 minutes ago                     elegant_davinci
```

#### Просмотр логов и процессов контейнера

Для контейнера `web2` просмотрены журналы и список процессов. Затем PID процесса сопоставлен с PID на хосте, проверено пространство имён PID и построена цепочка родительских процессов.

```text
root@linux:~# docker logs web2
docker top web2
/docker-entrypoint.sh: /docker-entrypoint.d/ is not empty, will attempt to perform configuration
/docker-entrypoint.sh: Looking for shell scripts in /docker-entrypoint.d/
/docker-entrypoint.sh: Launching /docker-entrypoint.d/10-listen-on-ipv6-by-default.sh
10-listen-on-ipv6-by-default.sh: info: Getting the checksum of /etc/nginx/conf.d/default.conf
10-listen-on-ipv6-by-default.sh: info: Enabled listen on IPv6 in /etc/nginx/conf.d/default.conf
/docker-entrypoint.sh: Sourcing /docker-entrypoint.d/15-local-resolvers.envsh
/docker-entrypoint.sh: Launching /docker-entrypoint.d/20-envsubst-on-templates.sh
/docker-entrypoint.sh: Launching /docker-entrypoint.d/30-tune-worker-processes.sh
/docker-entrypoint.sh: Configuration complete; ready for start up
2026/12/19 10:50:21 [notice] 1#1: using the "epoll" event method
2026/12/19 10:50:21 [notice] 1#1: nginx/1.31.11
2026/12/19 10:50:21 [notice] 1#1: built by gcc 14.2.0 (Debian 14.2.0-19)
2026/12/19 10:50:21 [notice] 1#1: OS: Linux 6.12.107+deb13-amd64
2026/12/19 10:50:21 [notice] 1#1: getrlimit(RLIMIT_NOFILE): 1024:524288
2026/12/19 10:50:21 [notice] 1#1: start worker processes
2026/12/19 10:50:21 [notice] 1#1: start worker process 29
UID                 PID                 PPID                C                   STIME               TTY                 TIME                CMD
root                8750                8724                0                   13:50               ?                   00:00:00            nginx: master process nginx -g daemon off;
tss                 8795                8750                0                   13:50               ?                   00:00:00            nginx: worker process
root@linux:~# ps -ef | grep '[n]ginx'
docker inspect -f '{{.State.Pid}}' web2
grep NSpid /proc/8750/status
pstree -sp 8750
root        8750    8724  0 13:50 ?        00:00:00 nginx: master process nginx -g daemon off;
tss         8795    8750  0 13:50 ?        00:00:00 nginx: worker process
root        9042    9020  0 13:51 ?        00:00:00 nginx: master process nginx -g daemon off;
tss         9088    9042  0 13:51 ?        00:00:00 nginx: worker process
8750
NSpid:  8750    1
systemd(1)───containerd-shim(8724)───nginx(8750)───nginx(8795)
```
#### Проверка использования ресурсов и ограничений контейнера

Команда `docker stats --no-stream` использована для просмотра потребления ресурсов, а `docker inspect` — для проверки лимитов памяти, CPU и IP-адреса контейнера `web3`.

```text
root@linux:~# docker stats --no-stream
docker inspect web3 | grep -E '"(Memory|MemorySwap|NanoCpus|IPAddress)"'
CONTAINER ID   NAME      CPU %     MEM USAGE / LIMIT     MEM %     NET I/O         BLOCK I/O        PIDS
10ed71f38a1b   web3      0.00%     2.637MiB / 256MiB     1.03%     5.19kB / 126B   28.7kB / 4.1kB   2
79f5e4fd9a50   web2      0.00%     15.82MiB / 1.928GiB   0.80%     6.79kB / 126B   15MB / 8.19kB    2
            "Memory": 268435456,
            "NanoCpus": 500000000,
            "MemorySwap": 536870912,
                    "IPAddress": "172.17.0.3",
```

#### Безопасное удаление всех контейнеров с подтверждением

Подготовлен однострочник, который удаляет контейнеры только при точном вводе `I AM SURE`. Проверены отказ при неверном вводе, успешное удаление и повторный запуск при пустом списке контейнеров.

```text
root@linux:~# read -rp "Введите I AM SURE для удаления всех контейнеров: " a; if [ "$a" = "I AM SURE" ]; then docker ps -aq | xargs -r docker rm -f; else echo "CANCELED"; fi
Введите I AM SURE для удаления всех контейнеров: yes
CANCELED
root@linux:~# docker ps -a
CONTAINER ID   IMAGE     COMMAND                  CREATED         STATUS         PORTS     NAMES
b1e361a3590e   nginx     "/docker-entrypoint.…"   3 minutes ago   Up 3 minutes   80/tcp    t2
dc8ae665f037   nginx     "/docker-entrypoint.…"   3 minutes ago   Up 3 minutes   80/tcp    t1
root@linux:~# read -rp "Введите I AM SURE для удаления всех контейнеров: " a; if [ "$a" = "I AM SURE" ]; then docker ps -aq | xargs -r docker rm -f; else echo "CANCELED"; fi
Введите I AM SURE для удаления всех контейнеров: I AM SURE
b1e361a3590e
dc8ae665f037
root@linux:~# docker ps -a
CONTAINER ID   IMAGE     COMMAND   CREATED   STATUS    PORTS     NAMES
root@linux:~# read -rp "Введите I AM SURE для удаления всех контейнеров: " a; if [ "$a" = "I AM SURE" ]; then docker ps -aq | xargs -r docker rm -f; else echo "CANCELED"; fi
Введите I AM SURE для удаления всех контейнеров: I AM SURE
root@linux:~# docker ps -a
CONTAINER ID   IMAGE     COMMAND   CREATED   STATUS    PORTS     NAMES
```

### Часть 3. Образ и контейнер: commit и Dockerfile

#### Просмотр изменений контейнера командой docker diff

После установки nano в контейнере `base` просмотрены изменения его файловой системы относительно исходного образа. Буквы `A`, `C` и `D` обозначают добавленные, изменённые и удалённые файлы соответственно.


```text
root@linux:~# docker diff base | head -20
docker diff base | grep nano
C /root
A /root/.bash_history
C /usr
C /usr/bin
A /usr/bin/rnano
A /usr/bin/editor
A /usr/bin/pico
A /usr/bin/nano
C /usr/share
A /usr/share/nano
A /usr/share/nano/sql.nanorc
A /usr/share/nano/groff.nanorc
A /usr/share/nano/guile.nanorc
A /usr/share/nano/java.nanorc
A /usr/share/nano/makefile.nanorc
A /usr/share/nano/ocaml.nanorc
A /usr/share/nano/rust.nanorc
A /usr/share/nano/tcl.nanorc
A /usr/share/nano/debian
A /usr/share/nano/debian/debian.nanorc
A /etc/nanorc
A /usr/bin/rnano
A /usr/bin/nano
A /usr/share/doc/nano
A /usr/share/doc/nano/changelog.Debian.gz
A /usr/share/doc/nano/copyright
A /usr/share/doc/nano/examples
A /usr/share/doc-base/nano.nano
A /usr/share/doc-base/nano.nano-faq
A /usr/share/info/nano.info.gz
A /usr/share/nano
A /usr/share/nano/c.nanorc
A /usr/share/nano/changelog.nanorc
A /usr/share/nano/extra
A /usr/share/nano/extra/ada.nanorc
A /usr/share/nano/extra/fortran.nanorc
A /usr/share/nano/extra/haskell.nanorc
A /usr/share/nano/extra/povray.nanorc
A /usr/share/nano/extra/spec.nanorc
A /usr/share/nano/groff.nanorc
A /usr/share/nano/ocaml.nanorc
A /usr/share/nano/patch.nanorc
A /usr/share/nano/python.nanorc
A /usr/share/nano/nftables.nanorc
A /usr/share/nano/asm.nanorc
A /usr/share/nano/guile.nanorc
A /usr/share/nano/nanohelp.nanorc
A /usr/share/nano/tcl.nanorc
A /usr/share/nano/lua.nanorc
A /usr/share/nano/nanorc.nanorc
A /usr/share/nano/awk.nanorc
A /usr/share/nano/makefile.nanorc
A /usr/share/nano/php.nanorc
A /usr/share/nano/tex.nanorc
A /usr/share/nano/texinfo.nanorc
A /usr/share/nano/xml.nanorc
A /usr/share/nano/css.nanorc
A /usr/share/nano/debian.nanorc
A /usr/share/nano/json.nanorc
A /usr/share/nano/yaml.nanorc
A /usr/share/nano/default.nanorc
A /usr/share/nano/email.nanorc
A /usr/share/nano/go.nanorc
A /usr/share/nano/html.nanorc
A /usr/share/nano/man.nanorc
A /usr/share/nano/rust.nanorc
A /usr/share/nano/sh.nanorc
A /usr/share/nano/sql.nanorc
A /usr/share/nano/autoconf.nanorc
A /usr/share/nano/cmake.nanorc
A /usr/share/nano/debian
A /usr/share/nano/debian/debian.nanorc
A /usr/share/nano/elisp.nanorc
A /usr/share/nano/haskell.nanorc
A /usr/share/nano/markdown.nanorc
A /usr/share/nano/perl.nanorc
A /usr/share/nano/ruby.nanorc
A /usr/share/nano/java.nanorc
A /usr/share/nano/javascript.nanorc
A /usr/share/nano/objc.nanorc
A /usr/share/nano/po.nanorc
A /var/lib/dpkg/info/nano.conffiles
A /var/lib/dpkg/info/nano.postinst
A /var/lib/dpkg/info/nano.md5sums
A /var/lib/dpkg/info/nano.list
A /var/lib/dpkg/info/nano.prerm
```

#### Проверка исходного образа Ubuntu

Запущен новый контейнер из исходного образа `ubuntu:24.04`; проверка `which nano` показала, что установка nano в другом контейнере не изменила исходный образ.

```text
root@linux:~# docker run --rm ubuntu:24.04 which nano
echo "код возврата: $?"
код возврата: 1
```

#### Фиксация изменений контейнера командой docker commit

Изменения контейнера `base` сохранены в образе `my_ubuntu_nano`. Результат проверен по списку образов, истории слоёв и запуску нового контейнера.

```text
root@linux:~# docker commit base my_ubuntu_nano
docker images
docker image history my_ubuntu_nano
docker run --rm my_ubuntu_nano which nano
sha256:00644a4056e2d9c9086c411ae96ced3f471b0b1c353d9d23f22b2e5e339f0c38
                                                        i Info →   U  In Use
IMAGE                   ID             DISK USAGE   CONTENT SIZE   EXTRA
hello-world:latest      8c1bdbe92e92       25.9kB         9.49kB
my_ubuntu_nano:latest   00644a4056e2        216MB           70MB
nginx:latest            fcc9c3ed2bea        244MB         66.9MB
ubuntu:24.04            b70dd3c4c010        119MB         31.7MB    U
IMAGE          CREATED         CREATED BY                                      SIZE      COMMENT
00644a4056e2   4 seconds ago   /bin/bash                                       58MB
b70dd3c4c010   5 days ago      /bin/sh -c #(nop)  CMD ["/bin/bash"]            0B
<missing>      5 days ago      /bin/sh -c #(nop) ADD file:386e8095830c34a79…   87.7MB
<missing>      5 days ago      /bin/sh -c #(nop)  LABEL org.opencontainers.…   0B
<missing>      5 days ago      /bin/sh -c #(nop)  ARG LAUNCHPAD_BUILD_ARCH     0B
<missing>      5 days ago      /bin/sh -c #(nop)  ARG RELEASE                  0B
/usr/bin/nano
```

#### Создание Dockerfile

Для воспроизводимой сборки подготовлен Dockerfile на основе `ubuntu:24.04`. В одном слое устанавливаются `nano` и `iputils-ping`, после чего задаётся команда запуска оболочки Bash.

```text
FROM ubuntu:24.04
RUN apt-get update && apt-get install -y --no-install-recommends nano iputils-ping && rm -rf /var/lib/apt/lists/*
CMD ["/bin/bash"]
```

#### Сборка и проверка образа из Dockerfile

Образ `my-ubuntu:1.0` собран командой `docker build`. Проверено наличие nano и ping, а также выполнение ping внутри контейнера.

```text
[+] Building 609.1s (6/6) FINISHED                           docker:default
 => [internal] load build definition from Dockerfile                   0.1s
 => => transferring dockerfile: 189B                                   0.0s
 => [internal] load metadata for docker.io/library/ubuntu:24.04        0.1s
 => [internal] load .dockerignore                                      0.0s
 => => transferring context: 2B                                        0.0s
 => [1/2] FROM docker.io/library/ubuntu:24.04@sha256:b70dd3c4c01054b2  0.1s
 => => resolve docker.io/library/ubuntu:24.04@sha256:b70dd3c4c01054b2  0.0s
 => [2/2] RUN apt-get update && apt-get install -y --no-install-rec  607.7s
 => exporting to image                                                 0.8s
 => => exporting layers                                                0.5s
 => => exporting manifest sha256:1029688485ed9f601240c11656dbf3ec34b2  0.0s
 => => exporting config sha256:6c6596a4a7e5d961b65aecbd2e4c62160f463e  0.0s
 => => exporting attestation manifest sha256:12c4a3b33acd2781c32c3e1e  0.0s
 => => exporting manifest list sha256:cd34854c31ba04530b6054a20a2b595  0.0s
 => => naming to docker.io/library/my-ubuntu:1.0                       0.0s
 => => unpacking to docker.io/library/my-ubuntu:1.0                    0.1s
/usr/bin/nano
/usr/bin/ping
PING 127.0.0.1 (127.0.0.1) 56(84) bytes of data.
64 bytes from 127.0.0.1: icmp_seq=1 ttl=64 time=1.65 ms
64 bytes from 127.0.0.1: icmp_seq=2 ttl=64 time=0.034 ms

--- 127.0.0.1 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1004ms
rtt min/avg/max/mdev = 0.034/0.840/1.646/0.806 ms
```

#### Сравнение образов и истории слоёв

Сравнены размеры и история слоёв образов `my_ubuntu_nano` и `my-ubuntu:1.0`. История показывает различие между фиксацией изменённого контейнера и сборкой по инструкциям Dockerfile.

```text
root@linux:~/lab5/build# docker images | grep -E 'my_ubuntu_nano|my-ubuntu'
docker image history my_ubuntu_nano
docker image history my-ubuntu:1.0
my-ubuntu:1.0           cd34854c31ba        119MB         30.1MB
my_ubuntu_nano:latest   00644a4056e2        216MB           70MB
IMAGE          CREATED        CREATED BY                                      SIZE      COMMENT
00644a4056e2   20 hours ago   /bin/bash                                       58MB
b70dd3c4c010   6 days ago     /bin/sh -c #(nop)  CMD ["/bin/bash"]            0B
<missing>      6 days ago     /bin/sh -c #(nop) ADD file:386e8095830c34a79…   87.7MB
<missing>      6 days ago     /bin/sh -c #(nop)  LABEL org.opencontainers.…   0B
<missing>      6 days ago     /bin/sh -c #(nop)  ARG LAUNCHPAD_BUILD_ARCH     0B
<missing>      6 days ago     /bin/sh -c #(nop)  ARG RELEASE                  0B
IMAGE          CREATED         CREATED BY                                      SIZE      COMMENT
cd34854c31ba   2 minutes ago   CMD ["/bin/bash"]                               0B        buildkit.dockerfile.v0
<missing>      2 minutes ago   RUN /bin/sh -c apt-get update && apt-get ins…   1.33MB    buildkit.dockerfile.v0
<missing>      6 days ago      /bin/sh -c #(nop)  CMD ["/bin/bash"]            0B
<missing>      6 days ago      /bin/sh -c #(nop) ADD file:386e8095830c34a79…   87.7MB
<missing>      6 days ago      /bin/sh -c #(nop)  LABEL org.opencontainers.…   0B
<missing>      6 days ago      /bin/sh -c #(nop)  ARG LAUNCHPAD_BUILD_ARCH     0B
<missing>      6 days ago      /bin/sh -c #(nop)  ARG RELEASE                  0B
root@linux:~/lab5/build#
```

### Часть 4. Данные и сеть

#### Bind mount: обмен данными между хостом и контейнером

Каталог `/tmp/realdir` подключён в контейнер `d1`. Проверено чтение файла с хоста из контейнера и создание файла в контейнере с последующим чтением на хосте.


```text
root@linux:~/lab5/build# docker rmi my_ubuntu_nano
docker ps -a
cd ~/lab5
Untagged: my_ubuntu_nano:latest
Deleted: sha256:00644a4056e2d9c9086c411ae96ced3f471b0b1c353d9d23f22b2e5e339f0c38
CONTAINER ID   IMAGE     COMMAND   CREATED   STATUS    PORTS     NAMES
root@linux:~/lab5# mkdir -p /tmp/realdir
echo "файл с хоста" > /tmp/realdir/host.txt

docker run -d --name d1 -v /tmp/realdir:/app ubuntu:24.04 sleep infinity
docker exec d1 ls -l /app
docker exec d1 sh -c 'echo "файл из контейнера" > /app/from_container.txt'
ls -l /tmp/realdir
cat /tmp/realdir/from_container.txt
81288aa54d4430b6d5156d715b88ab355a537b13a672b1de7ff3dd6a758f84fd
total 4
-rw-rw-r-- 1 root root 23 Dec 21 16:06 host.txt
итого 8
-rw-r--r-- 1 root root 35 дек 21 19:06 from_container.txt
-rw-rw-r-- 1 root root 23 дек 21 19:06 host.txt
файл из контейнера
```
#### Именованный том Docker и сохранение данных

Создан том `my_data`, подключённый к контейнеру `d2`. После удаления контейнера создан новый контейнер `d3` с тем же томом; файл сохранился. Дополнительно проверены список томов и точка хранения на хосте.

```text
root@linux:~/lab5# docker volume create my_data
docker run -d --name d2 -v my_data:/data ubuntu:24.04 sleep infinity
docker exec d2 sh -c 'echo "данные в томе" > /data/keep.txt'
docker exec d2 cat /data/keep.txt

docker rm -f d2
docker run -d --name d3 -v my_data:/data ubuntu:24.04 sleep infinity
docker exec d3 cat /data/keep.txt

docker volume ls
docker volume inspect my_data
ls -l /var/lib/docker/volumes/my_data/_data
my_data
e6e8633af0116545031255b9dfbfeef23596603750f059d3c949d8ee0246e278
данные в томе
d2
946d707206a658419f3f9c0343a3b11c447820d025bf601d5d07b85e5236011d
данные в томе
DRIVER    VOLUME NAME
local     my_data
[
    {
        "CreatedAt": "2026-12-21T19:07:27+03:00",
        "Driver": "local",
        "Labels": null,
        "Mountpoint": "/var/lib/docker/volumes/my_data/_data",
        "Name": "my_data",
        "Options": null,
        "Scope": "local"
    }
]
итого 4
-rw-r--r-- 1 root root 25 дек 21 19:07 keep.txt
```
#### Копирование файлов командой docker cp

Проверено копирование файла с хоста в контейнер и обратное копирование из контейнера на хост.

```text
root@linux:~/lab5# echo "копия с хоста" > /tmp/cp_in.txt
docker cp /tmp/cp_in.txt d3:/app_cp.txt
docker exec d3 cat /app_cp.txt
docker exec d3 sh -c 'echo "копия из контейнера" > /tmp_out.txt'
docker cp d3:/tmp_out.txt /tmp/cp_out.txt
cat /tmp/cp_out.txt
Successfully copied 25B (transferred 2.05kB) to d3:/app_cp.txt
копия с хоста
Successfully copied 37B (transferred 2.05kB) to /tmp/cp_out.txt
копия из контейнера
```
#### Публикация порта контейнера

Контейнер nginx запущен с публикацией порта `8080` хоста на порт `80` контейнера. Выполнена проверка HTTP-запросом и просмотр прослушиваемого порта командой `ss`.

```text
root@linux:~/lab5# docker run -d --name web -p 8080:80 nginx
curl -I http://localhost:8080
ss -ltnp | grep 8080
e286ef465e1294856b75bacd737a6fd27f0fd4fa5209cb74d1b7745b1d65ef41
curl: (56) Recv failure: Соединение разорвано другой стороной
LISTEN 0      4096         0.0.0.0:8080      0.0.0.0:*    users:(("docker-proxy",pid=3147,fd=8))
LISTEN 0      4096            [::]:8080         [::]:*    users:(("docker-proxy",pid=3151,fd=8))
root@linux:~/lab5#
```
#### Пользовательская сеть и связь контейнеров по имени

Создана сеть `my_network`, в неё подключены контейнеры `u1` и `u2`. Проверено разрешение имени контейнера через встроенный DNS Docker и сетевое соединение командой ping.

```text
root@linux:~/lab5# docker network create my_network
docker run -dit --name u1 --network my_network my-ubuntu:1.0
docker run -dit --name u2 --network my_network my-ubuntu:1.0
docker exec u1 ping -c 2 u2
docker network ls
docker network inspect my_network
cc6fbc0a42df629ae2bc0745b1d1c83d1a614c0032122c55033473b5facf6b79
d187280e8a9865445a568095d9f9118a7e51bda99122866d3417513d8c0e79ca
af2d80eff8fbe984d8b68b20d20ea2712035b845dbc9d3b3bc3b908e0a3cd161
PING u2 (172.18.0.3) 56(84) bytes of data.
64 bytes from u2.my_network (172.18.0.3): icmp_seq=1 ttl=64 time=0.702 ms
64 bytes from u2.my_network (172.18.0.3): icmp_seq=2 ttl=64 time=0.051 ms

--- u2 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1001ms
rtt min/avg/max/mdev = 0.051/0.376/0.702/0.325 ms
NETWORK ID     NAME         DRIVER    SCOPE
d5b6d588a831   bridge       bridge    local
534444b9feea   host         host      local
cc6fbc0a42df   my_network   bridge    local
53741cdd2f3c   none         null      local
[
    {
        "Name": "my_network",
        "Id": "cc6fbc0a42df629ae2bc0745b1d1c83d1a614c0032122c55033473b5facf6b79",
        "Created": "2026-12-21T19:09:39.211513471+03:00",
        "Scope": "local",
        "Driver": "bridge",
        "EnableIPv4": true,
        "EnableIPv6": false,
        "IPAM": {
            "Driver": "default",
            "Options": {},
            "Config": [
                {
                    "Subnet": "172.18.0.0/16",
                    "Gateway": "172.18.0.1"
                }
            ]
        },
        "Internal": false,
        "Attachable": false,
        "Ingress": false,
        "ConfigFrom": {
            "Network": ""
        },
        "ConfigOnly": false,
        "Options": {},
        "Labels": {},
        "Containers": {
            "af2d80eff8fbe984d8b68b20d20ea2712035b845dbc9d3b3bc3b908e0a3cd161": {
                "Name": "u2",
                "EndpointID": "9cf1bf5e18d853524a28a1174f52ce264cb964a4943b32d2078c295fda494ad3",
                "MacAddress": "96:56:31:ad:55:a0",
                "IPv4Address": "172.18.0.3/16",
                "IPv6Address": ""
            },
            "d187280e8a9865445a568095d9f9118a7e51bda99122866d3417513d8c0e79ca": {
                "Name": "u1",
                "EndpointID": "e85484f970fc816285d7f2e65c4dc4d45809a022c63b6cf66263fe97a349b1fb",
                "MacAddress": "5e:37:fd:16:9d:ce",
                "IPv4Address": "172.18.0.2/16",
                "IPv6Address": ""
            }
        },
        "Status": {
            "IPAM": {
                "Subnets": {
                    "172.18.0.0/16": {
                        "IPsInUse": 5,
                        "DynamicIPsAvailable": 65531
                    }
                }
            }
        }
    }
]
```

### Часть 5. Развёртывание WordPress и MySQL

#### Запуск контейнера базы данных MySQL

Для приложения создана пользовательская сеть `wp_net`. Контейнер `wp_db` запущен с базой данных и пользователем WordPress; каталог данных MySQL вынесен на хост с помощью bind mount.


```text
root@linux:~/lab5# docker run -d --name wp_db \
  --network wp_net \
  -v /wp/db_data:/var/lib/mysql \
  -e MYSQL_ROOT_PASSWORD=rootpass123 \
  -e MYSQL_DATABASE=wordpress \
  -e MYSQL_USER=wpuser \
  -e MYSQL_PASSWORD=wppass123 \
  mysql:8.0
896f3c58f382988443ed316e0ffa24bfd76c99272e44dc6dba4e5f0ba43a1b01
```

| Ключ | Поясннение                                                                                                              |
|---|-------------------------------------------------------------------------------------------------------------------------|
| `-d` | Запуск в фоне (detached): контейнер работает как служба, терминал остаётся свободным                                    |
| `--name wp_db` | Имя контейнера. В пользовательской сети оно же serves именем DNS — по нему WordPress обращается к БД                    |
| `--network wp_net` | Подключение к пользовательской сети `wp_net`, где работает встроенный DNS Docker и контейнеры видят друг друга по именам |
| `-v /wp/db_data:/var/lib/mysql` | Bind mount: слева каталог хоста, справа каталог контейнера. Файлы БД хранятся на хосте и переживают удаление контейнера |
| `-e MYSQL_ROOT_PASSWORD=rootpass123` | Пароль суперпользователя root MySQL, задаётся при первичной инициализации БД                                            |
| `-e MYSQL_DATABASE=wordpress` | Создать базу данных `wordpress` при первом старте (только если каталог данных пуст)                                     |
| `-e MYSQL_USER=wpuser` | Создать пользователя `wpuser` с правами на базу `MYSQL_DATABASE`                                                        |
| `-e MYSQL_PASSWORD=wppass123` | Пароль пользователя `wpuser`                                                                                            |
| `mysql:8.0` | Образ с конкретным тегом версии, а не `latest` — для воспроизводимости                                                  |
| отсутствие `-p` | Порт 3306 наружу не публикуется: БД доступна только контейнерам сети `wp_net`, из внешней сети подключиться нельзя      |

#### Запуск контейнера WordPress

Контейнер `wp_web` подключён к той же сети, получил параметры подключения к базе данных через переменные окружения и опубликовал веб-порт `8080`.

```text
root@linux:~/lab5# docker run -d --name wp_web \
  --network wp_net \
  -p 8080:80 \
  -v /wp/wp_data:/var/www/html/wp-content \
  -e WORDPRESS_DB_HOST=wp_db \
  -e WORDPRESS_DB_NAME=wordpress \
  -e WORDPRESS_DB_USER=wpuser \
  -e WORDPRESS_DB_PASSWORD=wppass123 \
  wordpress:6.8-php8.3-apache
ec8c65dba7461c056e2073ab9f46baf2b264e88a08820b2a1528b724303f8534
```

| Ключ | Пояснение                                                                                                                                                                                                          |
|---|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `-d` | Запуск в фоне (detached): контейнер работает как служба, терминал остаётся свободным                                                                                                                               |
| `--name wp_web` | Имя контейнера, по нему удобно обращаться в командах `logs`, `inspect`, `exec`                                                                                                                                     |
| `--network wp_net` | Подключение к той же пользовательской сети, что и `wp_db`. В ней работает встроенный DNS Docker, поэтому имя `wp_db` разрешается в IP контейнера БД                                                                |
| `-p 8080:80` | Публикация порта: слева порт хоста (ВМ), справа порт контейнера. Обращения на порт 8080 ВМ перенаправляются на порт 80 контейнера, где слушает Apache. Без этого ключа сайт был бы доступен только из сетей Docker |
| `-v /wp/wp_data:/var/www/html/wp-content` | Bind mount: слева каталог хоста, справа каталог контейнера. Темы, плагины и загруженные файлы хранятся на хосте и переживают удаление контейнера                                                                   |
| `-e WORDPRESS_DB_HOST=wp_db` | Адрес БД задаётся **именем контейнера**, а не IP-адресом: IP меняется при пересоздании, имя в пользовательской сети остаётся. Устаревший ключ `--link` не используется                                             |
| `-e WORDPRESS_DB_NAME=wordpress` | Имя базы данных; совпадает с `MYSQL_DATABASE` контейнера `wp_db`                                                                                                                                                   |
| `-e WORDPRESS_DB_USER=wpuser` | Пользователь БД; совпадает с `MYSQL_USER` контейнера `wp_db`                                                                                                                                                       |
| `-e WORDPRESS_DB_PASSWORD=wppass123` | Пароль пользователя БД; совпадает с `MYSQL_PASSWORD` контейнера `wp_db`                                                                                                                                            |
| `wordpress:6.8-php8.3-apache` | Образ с конкретным тегом: WordPress 6.8 на PHP 8.3 под Apache. Тег `latest` не используется ради воспроизводимости                                                                                                 |

#### Проверка работы связки WordPress и MySQL

Проверены состояние контейнеров, журналы, потребление ресурсов и HTTP-ответ сайта. Ответ `HTTP/1.1 200 OK` подтверждает доступность WordPress через опубликованный порт.

```text
root@linux:~/lab5# docker ps
docker logs wp_db | tail -20
docker logs wp_web | tail -20
docker stats --no-stream
curl -I http://localhost:8080
CONTAINER ID   IMAGE                         COMMAND                  CREATED         STATUS         PORTS                                     NAMES
ec8c65dba746   wordpress:6.8-php8.3-apache   "docker-entrypoint.s…"   2 minutes ago   Up 2 minutes   0.0.0.0:8080->80/tcp, [::]:8080->80/tcp   wp_web
896f3c58f382   mysql:8.0                     "docker-entrypoint.s…"   4 minutes ago   Up 4 minutes   3306/tcp, 33060/tcp                       wp_db
2026-12-21T16:21:30.046127Z 0 [Warning] [MY-011068] [Server] The syntax '--skip-host-cache' is deprecated and will be removed in a future release. Please use SET GLOBAL host_cache_size=0 instead.
2026-12-21T16:21:30.047470Z 0 [System] [MY-013169] [Server] /usr/sbin/mysqld (mysqld 8.0.46) initializing of server in progress as process 79
2026-12-21T16:21:30.069055Z 1 [System] [MY-013576] [InnoDB] InnoDB initialization has started.
2026-12-21T16:21:32.220472Z 1 [System] [MY-013577] [InnoDB] InnoDB initialization has ended.
2026-12-21T16:21:34.980938Z 6 [Warning] [MY-010453] [Server] root@localhost is created with an empty password ! Please consider switching off the --initialize-insecure option.
2026-12-21T16:21:43.240994Z 0 [Warning] [MY-011068] [Server] The syntax '--skip-host-cache' is deprecated and will be removed in a future release. Please use SET GLOBAL host_cache_size=0 instead.
2026-12-21T16:21:43.276180Z 0 [System] [MY-010116] [Server] /usr/sbin/mysqld (mysqld 8.0.46) starting as process 119
2026-12-21T16:21:43.568395Z 1 [System] [MY-013576] [InnoDB] InnoDB initialization has started.
2026-12-21T16:21:47.703038Z 1 [System] [MY-013577] [InnoDB] InnoDB initialization has ended.
2026-12-21T16:21:49.576061Z 0 [Warning] [MY-010068] [Server] CA certificate ca.pem is self signed.
2026-12-21T16:21:49.576293Z 0 [System] [MY-013602] [Server] Channel mysql_main configured to support TLS. Encrypted connections are now supported for this channel.
2026-12-21T16:21:49.584741Z 0 [Warning] [MY-011810] [Server] Insecure configuration for --pid-file: Location '/var/run/mysqld' in the path is accessible to all OS users. Consider choosing a different directory.
2026-12-21T16:21:49.613743Z 0 [System] [MY-011323] [Server] X Plugin ready for connections. Socket: /var/run/mysqld/mysqlx.sock
2026-12-21T16:21:49.616418Z 0 [System] [MY-010931] [Server] /usr/sbin/mysqld: ready for connections. Version: '8.0.46'  socket: '/var/run/mysqld/mysqld.sock'  port: 0  MySQL Community Server - GPL.
Warning: Unable to load '/usr/share/zoneinfo/iso3166.tab' as time zone. Skipping it.
Warning: Unable to load '/usr/share/zoneinfo/leap-seconds.list' as time zone. Skipping it.
Warning: Unable to load '/usr/share/zoneinfo/leapseconds' as time zone. Skipping it.
Warning: Unable to load '/usr/share/zoneinfo/tzdata.zi' as time zone. Skipping it.
Warning: Unable to load '/usr/share/zoneinfo/zone.tab' as time zone. Skipping it.
Warning: Unable to load '/usr/share/zoneinfo/zone1970.tab' as time zone. Skipping it.
2026-12-21T16:22:18.636386Z 13 [System] [MY-013172] [Server] Received SHUTDOWN from user root. Shutting down mysqld (Version: 8.0.46).
2026-12-21T16:22:22.506945Z 0 [System] [MY-010910] [Server] /usr/sbin/mysqld: Shutdown complete (mysqld 8.0.46)  MySQL Community Server - GPL.
2026-12-21T16:22:23.628858Z 0 [Warning] [MY-011068] [Server] The syntax '--skip-host-cache' is deprecated and will be removed in a future release. Please use SET GLOBAL host_cache_size=0 instead.
2026-12-21T16:22:23.638135Z 0 [System] [MY-010116] [Server] /usr/sbin/mysqld (mysqld 8.0.46) starting as process 1
2026-12-21T16:22:23.660402Z 1 [System] [MY-013576] [InnoDB] InnoDB initialization has started.
2026-12-21T16:22:25.175783Z 1 [System] [MY-013577] [InnoDB] InnoDB initialization has ended.
2026-12-21T16:22:26.015844Z 0 [Warning] [MY-010068] [Server] CA certificate ca.pem is self signed.
2026-12-21T16:22:26.016004Z 0 [System] [MY-013602] [Server] Channel mysql_main configured to support TLS. Encrypted connections are now supported for this channel.
2026-12-21T16:22:26.024812Z 0 [Warning] [MY-011810] [Server] Insecure configuration for --pid-file: Location '/var/run/mysqld' in the path is accessible to all OS users. Consider choosing a different directory.
2026-12-21T16:22:26.050090Z 0 [System] [MY-011323] [Server] X Plugin ready for connections. Bind-address: '::' port: 33060, socket: /var/run/mysqld/mysqlx.sock
2026-12-21T16:22:26.050638Z 0 [System] [MY-010931] [Server] /usr/sbin/mysqld: ready for connections. Version: '8.0.46'  socket: '/var/run/mysqld/mysqld.sock'  port: 3306  MySQL Community Server - GPL.
2026-12-21 16:21:29+00:00 [Note] [Entrypoint]: Entrypoint script for MySQL Server 8.0.46-1.el9 started.
2026-12-21 16:21:29+00:00 [Note] [Entrypoint]: Switching to dedicated user 'mysql'
2026-12-21 16:21:29+00:00 [Note] [Entrypoint]: Entrypoint script for MySQL Server 8.0.46-1.el9 started.
2026-12-21 16:21:30+00:00 [Note] [Entrypoint]: Initializing database files
2026-12-21 16:21:41+00:00 [Note] [Entrypoint]: Database files initialized
2026-12-21 16:21:41+00:00 [Note] [Entrypoint]: Starting temporary server
2026-12-21 16:21:49+00:00 [Note] [Entrypoint]: Temporary server started.
'/var/lib/mysql/mysql.sock' -> '/var/run/mysqld/mysqld.sock'
2026-12-21 16:22:18+00:00 [Note] [Entrypoint]: Creating database wordpress
2026-12-21 16:22:18+00:00 [Note] [Entrypoint]: Creating user wpuser
2026-12-21 16:22:18+00:00 [Note] [Entrypoint]: Giving user wpuser access to schema wordpress

2026-12-21 16:22:18+00:00 [Note] [Entrypoint]: Stopping temporary server
2026-12-21 16:22:22+00:00 [Note] [Entrypoint]: Temporary server stopped

2026-12-21 16:22:22+00:00 [Note] [Entrypoint]: MySQL init process done. Ready for start up.

WordPress not found in /var/www/html - copying now...
Complete! WordPress has been successfully copied to /var/www/html
No 'wp-config.php' found in /var/www/html, but 'WORDPRESS_...' variables supplied; copying 'wp-config-docker.php' (WORDPRESS_DB_HOST WORDPRESS_DB_NAME WORDPRESS_DB_PASSWORD WORDPRESS_DB_USER)
AH00558: apache2: Could not reliably determine the server's fully qualified domain name, using 172.18.0.3. Set the 'ServerName' directive globally to suppress this message
AH00558: apache2: Could not reliably determine the server's fully qualified domain name, using 172.18.0.3. Set the 'ServerName' directive globally to suppress this message
[Mon Dec 21 16:23:22.303585 2026] [mpm_prefork:notice] [pid 1:tid 1] AH00163: Apache/2.4.65 (Debian) PHP/8.3.28 configured -- resuming normal operations
[Mon Dec 21 16:23:22.310493 2026] [core:notice] [pid 1:tid 1] AH00094: Command line: 'apache2 -D FOREGROUND'
CONTAINER ID   NAME      CPU %     MEM USAGE / LIMIT     MEM %     NET I/O         BLOCK I/O        PIDS
ec8c65dba746   wp_web    0.00%     75.64MiB / 1.928GiB   3.83%     3.54kB / 126B   135MB / 83.1MB   6
896f3c58f382   wp_db     1.13%     411.6MiB / 1.928GiB   20.85%    8.08kB / 126B   67.8MB / 270MB   38
HTTP/1.1 302 Found
Date: Mon, 21 Dec 2026 16:26:09 GMT
Server: Apache/2.4.65 (Debian)
X-Powered-By: PHP/8.3.28
Expires: Wed, 11 Jan 1984 05:00:00 GMT
Cache-Control: no-cache, must-revalidate, max-age=0, no-store, private
X-Redirect-By: WordPress
Location: http://localhost:8080/wp-admin/install.php
Content-Type: text/html; charset=UTF-8

```

![Запись WordPress, созданная в Блоке А](img.png)

б
1.1
```text
MYSQL_ROOT_PASSWORD=rootpass123
MYSQL_DATABASE=wordpress
MYSQL_USER=wpuser
MYSQL_PASSWORD=wppass123
```
2.2
```text
WORDPRESS_DB_HOST=wp_db
WORDPRESS_DB_NAME=wordpress
WORDPRESS_DB_USER=wpuser
WORDPRESS_DB_PASSWORD=wppass123
```

3.3
```text
root@linux:~# chmod 600 /wp/db.env /wp/wp.env
ls -l /wp/db.env /wp/wp.env
-rw------- 1 root root 100 дек 21 22:42 /wp/db.env
-rw------- 1 root root 109 дек 21 22:43 /wp/wp.env
```

4.4
```text
root@linux:~# docker run -d --name wp_db \
  --network wp_net \
  --restart unless-stopped \
  --memory=512m --cpus=0.5 \
  -v /wp/db_data:/var/lib/mysql \
  --env-file /wp/db.env \
  mysql:8.0
7b17e710e31761ddb2b6d0a21ccdf3ff517c2e4db9a7162df4212578cd87caa5
root@linux:~# docker run -d --name wp_web \
  --network wp_net \
  --restart unless-stopped \
  --memory=512m --cpus=0.5 \
  -p 8080:80 \
  -v /wp/wp_data:/var/www/html/wp-content \
  --env-file /wp/wp.env \
  wordpress:6.8-php8.3-apache
84aa9f044de964fa91429ccb2d898c40527cce6617eebd045c23aaa30bf9ddf8
```
5.5
```text
root@linux:~# docker ps
curl -I http://localhost:8080
docker inspect -f '{{.Name}} Memory={{.HostConfig.Memory}} NanoCpus={{.HostConfig.NanoCpus}} OOM={{.State.OOMKilled}}' wp_db wp_web
docker stats --no-stream
CONTAINER ID   IMAGE                         COMMAND                  CREATED          STATUS          PORTS                                     NAMES
84aa9f044de9   wordpress:6.8-php8.3-apache   "docker-entrypoint.s…"   19 seconds ago   Up 18 seconds   0.0.0.0:8080->80/tcp, [::]:8080->80/tcp   wp_web
7b17e710e317   mysql:8.0                     "docker-entrypoint.s…"   28 seconds ago   Up 27 seconds   3306/tcp, 33060/tcp                       wp_db
HTTP/1.1 200 OK
Date: Mon, 21 Dec 2026 19:44:30 GMT
Server: Apache/2.4.65 (Debian)
X-Powered-By: PHP/8.3.28
Link: <http://127.0.0.1:8080/index.php?rest_route=/>; rel="https://api.w.org/"
Content-Type: text/html; charset=UTF-8

/wp_db Memory=536870912 NanoCpus=500000000 OOM=false
/wp_web Memory=536870912 NanoCpus=500000000 OOM=false
CONTAINER ID   NAME      CPU %     MEM USAGE / LIMIT   MEM %     NET I/O           BLOCK I/O         PIDS
84aa9f044de9   wp_web    0.00%     59.66MiB / 512MiB   11.65%    83.8kB / 5.51kB   71.5MB / 67.5MB   7
7b17e710e317   wp_db     1.79%     366.6MiB / 512MiB   71.60%    7.89kB / 80.8kB   1.18MB / 15.1MB   39
```

6.6
![Запись WordPress, созданная в Блоке А](img_1.png)

### Часть 6. Доработка скрипта инвентаризации

#### Скрипт инвентаризации с поддержкой Docker

В скрипт `script_passport_v5.sh` добавлена проверка наличия Docker и состояния службы. При активной службе собираются версии клиента и сервера, список образов и запущенных контейнеров; при остановленной службе или отсутствии Docker формируется соответствующее сообщение.

```bash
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
```

#### Проверка отчёта при активной службе Docker

Из сформированного отчёта извлечён раздел Docker. В нём отображаются версии клиента и сервера, установленные образы и запущенные контейнеры WordPress и MySQL.

```text
root@linux:~# sed -n '/=== Docker ===/,$p' ~/PASSPORT/inv_docker_active.txt
=== Docker ===
Служба docker: active

Версии:
  Клиент: 29.10.2
  Сервер: 29.10.2

Образы:
РЕПОЗИТОРИЙ  ТЕГ                ID            РАЗМЕР
my-ubuntu    1.0                cd34854c31ba  119MB
nginx        latest             fcc9c3ed2bea  244MB
ubuntu       24.04              b70dd3c4c010  119MB
mysql        8.0                7dcddc01f13b  1.1GB
hello-world  latest             8c1bdbe92e92  25.9kB
wordpress    6.8-php8.3-apache  30bff39330d1  1.06GB

Запущенные контейнеры:
ID            ИМЯ     ОБРАЗ                        СТАТУС         ПОРТЫ
84aa9f044de9  wp_web  wordpress:6.8-php8.3-apache  Up 53 minutes  0.0.0.0:8080->80/tcp, [::]:8080->80/tcp
7b17e710e317  wp_db   mysql:8.0                    Up 53 minutes  3306/tcp, 33060/tcp

```

#### Проверка отчёта при остановленной службе Docker

После остановки службы повторно сформирован отчёт. Скрипт корректно указал, что Docker установлен, но служба не запущена.

```text
root@linux:~# sed -n '/=== Docker ===/,$p' ~/PASSPORT/inv_docker_stopped.txt
=== Docker ===
Docker установлен, служба не запущена
Состояние службы docker: inactive

```

#### Проверка журнала запусков скрипта

Просмотрен журнал `report.log`, в котором сохраняются дата запуска, пользователь, имя хоста, версия формата отчёта, путь к файлу и статус выполнения.

```text
root@linux:~# cat ~/PASSPORT/log/report.log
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
2026-12-21 23:29:27 | user=root | host=linux | format=v5 | report=PASSPORT/inv_docker_active.txt | status=ok
Скрипт был запущен: Mon Dec 21 23:29:27 MSK 2026
2026-12-21 23:38:02 | user=root | host=linux | format=v5 | report=PASSPORT/inv_docker_active.txt | status=ok
Скрипт был запущен: Mon Dec 21 23:38:02 MSK 2026
2026-12-21 23:42:12 | user=root | host=linux | format=v5 | report=PASSPORT/inv_docker_stopped.txt | status=ok
Скрипт был запущен: Mon Dec 21 23:42:12 MSK 2026
root@linux:~#
```

#### Проверка очистки временных файлов

После завершения работы скрипта проверено содержимое каталога `PASSPORT/tmp`. Временные файлы удалены обработчиком завершения.

```text
root@linux:~# ls -la ~/PASSPORT/tmp
итого 8
drwxr-xr-x 2 root root 4096 дек 21 23:42 .
drwxr-xr-x 4 root root 4096 дек 21 23:42 ..
root@linux:~#

```

#### Проверка работы при отсутствии Docker

Проверено поведение скрипта в конфигурации, где команда Docker недоступна. Скрипт сформировал отчёт с сообщением «Docker не установлен» и завершился с кодом возврата `0`.

```text
sap-1@linux:~$ cd ~
chmod +x script_passport_v5.sh
command -v docker
sudo ./script_passport_v5.sh -o PASSPORT/inv_docker_absent.txt
echo "код возврата: $?"
sed -n '/=== Docker ===/,$p' PASSPORT/inv_docker_absent.txt
[sudo] пароль для sap-1:
Готово! Отчёт: PASSPORT/inv_docker_absent.txt
код возврата: 0
=== Docker ===
Docker не установлен

```
---

## Ответы на вопросы и задания

Ниже приведены ответы на контрольные вопросы по основным механизмам контейнеризации, работе с образами, хранилищем, сетями и скриптом инвентаризации.

**1. Чем контейнер отличается от виртуальной машины? Какие механизмы ядра Linux обеспечивают изоляцию контейнера?**

Виртуальная машина — это полноценная ОС со своим ядром, которая работает поверх гипервизора и виртуального оборудования: она загружается десятки секунд и занимает гигабайты. Контейнер собственного ядра не имеет — его процессы выполняются на ядре хоста, изолируется только окружение, поэтому контейнер стартует за секунды и весит столько, сколько весят его образ и внесённые изменения. Плата за это — более слабая изоляция и привязка к ядру и архитектуре хоста. Изоляцию обеспечивают механизмы ядра: пространства имён (PID, network, mount, UTS, IPC, user) ограничивают то, что процесс «видит» — свои процессы, свою сеть, свои точки монтирования; cgroups ограничивают количество ресурсов (память, процессорное время); слоистая файловая система OverlayFS даёт каждому контейнеру собственный изменяемый слой поверх слоёв образа, доступных только для чтения. Дополнительно действуют capabilities, seccomp и AppArmor — в `docker system info` они видны в блоке Security Options.

**2. Чем образ отличается от контейнера? Что происходит с данными в контейнере при его удалении? Почему nano не появился в исходном образе ubuntu, когда вы установили его в контейнере?**

Образ — неизменяемый шаблон из слоёв только для чтения, а контейнер — запущенный экземпляр образа, поверх которого добавлен тонкий изменяемый слой для записи. Все изменения внутри контейнера (установленные пакеты, созданные файлы) попадают только в этот слой. При удалении контейнера изменяемый слой удаляется вместе со всеми изменениями; не теряются только данные, вынесенные наружу — в именованные тома и bind mount каталоги. Поэтому nano, установленный в контейнере `base`, не появился в образе ubuntu: установка писала в изменяемый слой контейнера, слои образа остались нетронутыми, и новый контейнер из того же образа (`docker run --rm ubuntu:24.04 which nano`) nano не нашёл.

**3. Что делает docker commit и что показывает docker diff? Какой слой контейнера попадает в новый образ, а что в образ не попадает?**

`docker diff` сравнивает файловую систему контейнера с образом и помечает файлы буквами: A — добавлен, C — изменён, D — удалён. `docker commit` берёт изменяемый слой контейнера и фиксирует его как новый верхний слой образа: после commit в `docker image history my_ubuntu_nano` появился дополнительный слой, и контейнеры из нового образа `my_ubuntu_nano` уже находили nano. В образ попадает только содержимое файловой системы изменяемого слоя. Не попадает содержимое смонтированных томов и bind mount каталогов, а также состояние процессов и памяти — это не файловые данные.

**4. Чем образ, созданный через commit, хуже образа из Dockerfile? Назовите не менее трёх причин и скажите, в каких случаях commit всё же уместен.**

Во-первых, образ из commit невоспроизводим: в `docker image history` у его верхнего слоя пустая колонка CREATED BY, то есть непонятно, какими командами он получен, и повторить сборку на другой машине нельзя. Во-вторых, в слой попадает всё лишнее, что накопилось в контейнере: кеши apt (в моём случае десятки мегабайт списков пакетов), история оболочки, логи, случайно введённые пароли — образ раздувается и может унести секреты. В-третьих, нет «рецепта»: файл не положишь в систему контроля версий, не сделаешь ревью, базовый образ неудобно обновлять. Commit уместен как инструмент отладки и эксперимента: зафиксировать состояние контейнера перед рискованными изменениями или сохранить результат разовой ручной настройки для анализа.

**5. Был ли контейнер MySQL доступен из внешней сети? Почему?**

Нет. В команде запуска `wp_db` не было ключа `-p`, поэтому порт 3306 не публиковался на хост: в `docker ps` у `wp_db` порты показаны как `3306/tcp, 33060/tcp` без отображения вида `0.0.0.0:3306->...`, в отличие от `wp_web` с его `0.0.0.0:8080->80/tcp`. Без публикации приложение доступно только из сетей Docker, то есть подключиться к базе могли контейнеры сети `wp_net` и процессы самой ВМ по внутреннему адресу. С основного компьютера напрямую к MySQL доступа не было — наружу смотрел только порт 8080 контейнера WordPress.

**6. Почему сайт после пересоздания контейнеров в Блоке Б остался доступным и с теми же данными?**

Потому что данные хранились не в контейнерах, а на хосте: файлы базы MySQL — в bind mount каталоге `/wp/db_data`, темы и загрузки WordPress — в `/wp/wp_data`. Новые контейнеры примонтировали те же каталоги, подключились к той же сети `wp_net`, где имя `wp_db` снова разрешилось в адрес базы, и получили те же переменные подключения. WordPress прочитал существующую базу и существующий wp-content, поэтому запись, созданная в Блоке А, осталась на месте, а повторной установки не потребовалось. Само ядро WordPress при этом скопировалось в новый контейнер заново (в логах было «WordPress not found in /var/www/html - copying now»), но на данные это не повлияло.

**7. Как в Docker автоматически запускать контейнеры при старте системы без docker-compose?**

Достаточно политики перезапуска: ключ `--restart unless-stopped` (или `always`) при создании контейнера плюс включённая служба демона (`systemctl enable docker`). После перезагрузки хоста демон поднимет такие контейнеры сам; разница в том, что `unless-stopped` не запускает контейнеры, остановленные вручную, а `always` поднимает всегда. Для уже созданного контейнера политику можно выставить командой `docker update --restart unless-stopped <имя>`. В Блоке Б эта политика была задана обоим контейнерам, и после `systemctl start docker` они поднялись без ручного `docker start`.

**8. Как поставить конкретную версию образа и почему тег latest нежелателен в учебных и производственных конфигурациях?**

Конкретная версия задаётся тегом при скачивании и в командах запуска: `docker pull mysql:8.0`, `docker run wordpress:6.8-php8.3-apache`, в Dockerfile — `FROM ubuntu:24.04`. Ещё строже — указывать digest образа (`@sha256:...`), тогда состав фиксируется полностью. Тег `latest` нежелателен, потому что это плавающая метка: сегодня и через месяц за ней стоит разный образ. В результате сборка или запуск на другой машине дают другую версию приложения, появляются неожиданные несовместимости («у меня работает, у тебя нет»), и воспроизвести старую среду невозможно. В работе поэтому везде использовались явные теги, включая `ubuntu:24.04` вместо `latest`.

**9. Как в Linux посмотреть строку запуска процесса (команду и её ключи), в том числе процесса контейнера?**

Обычные способы: `ps -ef` или `ps aux`, а чтобы строка не обрезалась — `ps -efww` / `ps auxww`; либо прочитать `cat /proc/<PID>/cmdline` и заменить нулевые байты пробелами (`tr '\0' ' '`). Для процесса контейнера удобнее `docker top <имя>`: вывод показывает хостовые PID и полные строки запуска — в работе это было `nginx: master process nginx -g daemon off;`. Тот же процесс на хосте находился через `ps -ef | grep '[n]ginx'`, и PID совпадал с `docker inspect -f '{{.State.Pid}}' web2`. Для системных служб строку запуска показывает `systemctl status <служба>`.

**10. В чём преимущество передачи параметров через файл (--env-file) по сравнению с ключами -e в командной строке?**

Пароли и прочие секреты не попадают в историю оболочки и не видны в списке процессов в момент запуска; файл можно хранить отдельно от команд, выдать ему права `chmod 600` и не класть в систему контроля версий. Команда запуска становится короче и читаемее, а набор параметров легко переиспользовать между контейнерами и менять, не правя длинную строку. Ограничение остаётся тем же: это всё равно секрет — переменные видны в `docker inspect` и в окружении процесса, так что файл нужно беречь и не публиковать.

**11. Чем опасна команда docker rm -f $(docker ps -aq)? Зачем в однострочнике нужен запрос подтверждения и что происходит с данными в bind mount после такой очистки?**

Команда удаляет все контейнеры машины без разбора и без вопроса: принудительно, сигналом SIGKILL, без корректного завершения процессов. На боевом или общем сервере так можно положить чужие службы и повредить базы, которые не успели закрыться. Запрос точной строки `I AM SURE` (плюс проверка `hostname` перед командой) защищает от опечатки и от запуска команды не на той машине. После такой очистки данные в bind mount каталогах и именованных томах остаются на хосте — `/wp/db_data` пережил и эту команду, и пересоздания контейнеров; безвозвратно теряется только изменяемый слой удалённых контейнеров, а сами контейнеры приходится создавать заново. Если контейнеров нет, `docker rm -f` получает пустой список аргументов и выдаёт ошибку — в однострочнике это обошли через `xargs -r`.

**12. Как ваш скрипт определяет, что Docker установлен и работает? Что покажет скрипт, если служба остановлена?**

Сначала проверяется наличие команды: `command -v docker`. Если её нет, в раздел «Docker» пишется строка «Docker не установлен», остальные пункты пропускаются, скрипт продолжает работу и завершается с нулевым кодом. Если команда есть, состояние службы определяется через `systemctl is-active docker`: при ответе, отличном от `active`, в отчёт попадает строка «Docker установлен, служба не запущена» и фактическое состояние службы, а версии, образы и контейнеры не запрашиваются — без демона обращения к `docker` дали бы ошибку сокета. При активной службе собираются версии клиента и сервера (`docker version --format`), образы (`docker images --format`) и запущенные контейнеры (`docker ps --format`); если контейнеров нет, выводится «Запущенных контейнеров нет». Все обращения к `docker` защищены перенаправлением ошибок, поэтому недоступность демона не приводит к аварийному завершению.
