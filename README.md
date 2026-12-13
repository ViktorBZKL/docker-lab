# Отчет
## lab1
### task01-ssh-server
```bash
$ ssh -p 2222 root@localhost
The authenticity of host '[localhost]:2222 ([::1]:2222)' can't be established.
ED25519 key fingerprint is SHA256:++qHNk/9YQGU2SvSWzHOt2pC1e3xA/l+wpIFlageRQk.
This key is not known by any other names.
Are you sure you want to continue connecting (yes/no/[fingerprint])? yes
Warning: Permanently added '[localhost]:2222' (ED25519) to the list of known hosts.
root@localhost's password:
```

### task02-ssh-keys
```bash
$ ssh -i ~/.ssh/docker_lab_key -p 2222 root@localhost hostname
d6fa1b6f27f6
```

### task03-scp
```bash
$ cat testfile.txt
Hello from container
```

```bash
root@d6fa1b6f27f6:/# cat /root/hostfile.txt
Hello from host
```

### task04-compose-files
Что будет в таблице `users` после первого запуска?
Будут три пользователя: Alice, Bob, Charlie.

```yml
services:
  web:
    build: .
    ports:
      # ВПИШИТЕ порт приложения (см. app.run в app.py): "ПОРТ:ПОРТ"
      - "5001:5001"
    depends_on:
      - db

  db:
    # ВПИШИТЕ образ PostgreSQL версии 13:
    image: postgres:13
    environment:
      POSTGRES_PASSWORD: mysecretpassword   # ВПИШИТЕ пароль (как в app.py)
      POSTGRES_DB: mydb
    volumes:
      - pgdata:/var/lib/postgresql/data
      - ./init.sql:/docker-entrypoint-initdb.d/init.sql

volumes:
  pgdata:
```

### task05-compose-up
```bash
$ curl http://localhost:5001
<h1>Users</h1><ul><li>Alice</li><li>Bob</li><li>Charlie</li></ul>
```
Что будет с таблицей `users`, если выполнить `docker compose down -v` (с флагом `-v`)?
Вся база данных исчезнет

### task06-dockerhub
```bash
$ docker push viktorbzkl/myapp-web:latest
The push refers to repository [docker.io/viktorbzkl/myapp-web]
07456f42885e: Pushed
b58c217dad7b: Pushed
d603a12ca218: Pushed
8513370efb1c: Pushed
d2a2207b52a4: Mounted from library/python
5d2d143f3d7f: Mounted from library/python
c3772b569c3a: Mounted from library/python
8d853c8add5d: Mounted from library/python
latest: digest: sha256:71d5a69a16bed0f5d12c8de5355a2e7d0795a8edefba6829c5af9e41bcefc696 size: 1991
```

Чем `build: .` отличается от `image: ...` в compose-файле?
`build: .` указывает на `Dockerfile` в текущем каталоге, а `image: ...` на готовый образ из реестра.

## lab2
### task00-debug-demos
#### demo01-vanished
Почему контейнер умер?
Контейнер живет, пока в нем что-либо выполняется.

#### demo02-pull
Сколько вариантов причины предлагает Docker?
Две: неправильное имя или регистрация

Docker предлагает залогиниться. Нужна ли здесь регистрация на самом деле? Какое из двух объяснений в сообщении — наше, и почему?
Регистрация не нужна, потому что образ имеет неправильное имя и это объяснение является нашим.

#### demo03-port
Что ответил Docker? Перепишите себе последнюю строку ошибки.
Bind for 0.0.0.0:81 failed: port is already allocated.

Кто занял порт? А в каком статусе остался второй контейнер?
Порт занял warm-p1, второй контейнер в статусе Created.

Получили **другую** ошибку? Какую?
You have to remove (or rename) that container to be able to reuse that name.

Почему два контейнера не могут слушать один и тот же порт — какая часть `-p` «общая», а какая у каждого своя?
Общая после двоеточия, а своя до.

Почему повтор неудачной команды дал новую ошибку про имя?
Потому что такой контейнер был создан, хоть и не запущен.

#### demo04-dns
Что ответил ping?
ping: bad address 'warm-a'

Теперь отвечает?
```bash
PING warm-a (172.20.0.2): 56 data bytes
64 bytes from 172.20.0.2: seq=0 ttl=64 time=0.875 ms

--- warm-a ping statistics ---
1 packets transmitted, 1 packets received, 0% packet loss
round-trip min/avg/max = 0.875/0.875/0.875 ms
```

Оба раза контейнеры были запущены почти одинаково, но в первый раз имя не находилось, а во второй — находилось. Что изменилось и почему в compose-файлах (задание 2 и дальше) такой проблемы нет?
После подключения обоих контейнеров к пользовательской сети заработал встроенный DNS Docker. Compose по умолчанию создаёт пользовательскую сеть проекта, поэтому сервисы в ней доступны друг другу по именам сервисов.

#### demo05-data
Куда исчез файл в шаге 2 и почему в шаге 3 он пережил удаление контейнера? Одной фразой: чем том отличается от «файловой системы контейнера»?
На самом компьютере, где запускаются контейнеры, не происходило сохранения данных. Затем мы создали том, который уже находится непосредственно на компьютере, поэтому файл пережил удаление. Том отличается тем, что не хранится внутри самого контейнера.

#### demo06-build
Прочитайте ошибку: какого файла не хватило и на каком шаге Dockerfile это сломалось?
Не хватило `app.py .`, сломалось на шаге `COPY app.py .`.

Работает? А сколько времени заняла повторная сборка и почему так быстро — найдите в выводе слово `CACHED`.
Повторная сборка заняла 0.3 секунды, так быстро из-за использования образа из кэша: `=> CACHED [1/2] FROM docker.io/library/python:3.12-slim@sha256`

Откуда COPY берёт файлы при сборке — и что такое «контекст сборки» в команде `docker build -t warm-app .` (на что указывает точка)?
`COPY` берет файлы из контекста, точка указывает на текущую папку, файл `app.py` берется из нее.