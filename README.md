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
Порт компьютера до двоеточия, порт контейнера после. Порты контейнера могут совпадать.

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
Не хватило `app.py`, сломалось на шаге `COPY app.py .`.

Работает? А сколько времени заняла повторная сборка и почему так быстро — найдите в выводе слово `CACHED`.
Повторная сборка заняла 0.3 секунды, так быстро из-за использования образа из кэша: `=> CACHED [1/2] FROM docker.io/library/python:3.12-slim@sha256`

Откуда COPY берёт файлы при сборке — и что такое «контекст сборки» в команде `docker build -t warm-app .` (на что указывает точка)?
`COPY` берет файлы из контекста, точка указывает на текущую папку, файл `app.py` берется из нее.

### task01-database
```bash
$ docker exec shopdb mysqladmin ping -ppassword
mysqladmin: [Warning] Using a password on the command line interface can be insecure.
mysqld is alive
```

```bash
mysql> SELECT name, price FROM products WHERE price < 100;
+--------------+-------+
| name         | price |
+--------------+-------+
| хлеб     |    40 |
| молоко |    80 |
+--------------+-------+
2 rows in set (0.00 sec)
```

Что произойдёт с таблицей `products`, если в команде запуска поменять имя тома на новое? А если
оставить том, но поменять `MYSQL_ROOT_PASSWORD` — поменяется ли пароль?
Если поменять имя тома, то будет создана новая база данных, таблица `products` пропадет. Если оставить, то пароль через `MYSQL_ROOT_PASSWORD` не изменить, нужно через SQL-команды менять пароль

### task02-wordpress
![alt text](image.png)

Почему запись пережила `docker compose down`, и что нужно сделать, чтобы она точно пропала?
Запись пережила команду, из-за того, что она не удаляет тома. Для их удаления нужно использовать `docker compose down -v`.

### task03-portainer
![alt text](image-1.png)

Что сможет злоумышленник, получивший доступ к веб-интерфейсу Portainer'а без пароля? Почему пароль администратора здесь — не формальность?
Злоумышленник сможет получить практически полный доступ к Docker, удалять/останавливать контейнеры, стирать данные и т.д. Пароль защищает не сам Portainer, а весь Docker.

### task04-filebrowser
```bash
$ ls -la ~/folder
total 1197
drwxr-xr-x 1 vikto 197121       0 Dec 14 15:54 ./
drwxr-xr-x 1 vikto 197121       0 Dec 14 15:48 ../
-rw-r--r-- 1 vikto 197121 1194325 Dec 14 15:54 cat.png
-rw-r--r-- 1 vikto 197121      50 Dec 14 15:48 hello.txt
drwxr-xr-x 1 vikto 197121       0 Dec 14 15:54 new_folder/
```
Назовите по одному сценарию, когда лучше том, а когда — bind mount. Подсказка: где вы хотели бы видеть файлы обычным Проводником/Finder'ом, а где — нет?

Данные для базы данных лучше хранить в томах, а bind mount удобнее для работы с файлами в File Browser.

### task05-broken-compose
`broken01.yml`: вместо `ports` было написано `port`.
`broken02.yml`: в `MYSQL_ROOT_PASSWORD` была опечатка, поэтому MySQL не получал пароль и завершался с ошибкой.
`broken03.yml`: у двух сервисов был одинаковый внешний порт `8084`. У второго поменял его на `8086`.
`broken04.yml`: сервис назывался `backand`, а команда ping обращалась к `backend`.

В каком из четырёх случаев помогла команда `docker compose config`, а в каких — только `logs`? Почему?

В первом случае `config` сразу показала неправильный параметр `port`. Во втором и четвёртом причины ошибок видны в логах, так как сами compose-файлы написаны корректно. В третьем конфликт портов показала команда запуска, но одинаковые порты можно заметить и через `config`.

Какая из ошибок самая коварная — та, что не мешает запуску, но ломает работу? Обоснуйте.
Опечатка в 4 файле. Нужно в логах выискивать ошибку.

### task06-container-hunt

Заполните пропуски и приложите файл к отчёту. К каждому ответу —
команда, которой вы это узнали.

1. Работает контейнеров: 4, всего запущено: 5.
   Пропал из списка: ghost-01.
   Команды: `docker ps` и `docker ps -a`

2. Последние слова пропавшего контейнера: «я был здесь, но мне пора».
   Команда: `docker logs ghost-01`

3. Внешний порт web-01: 18080. В браузере: Welcome to nginx!.
   Команда: `docker port web-01`

4. IP-адрес cache-01: 172.17.0.3.
   Команда: `docker inspect cache-01`

5. Пароль db-01: hunter2. Нашёлся в поле: Config.Env.
   Команда: `docker inspect db-01`

6. Самый тяжёлый образ: postgres (307MB).
   Команда: `docker image ls`

7. sleeper-01 выполняет команду: sleep 3600.
   Команда: `docker inspect sleeper-01`

Вопрос письменно (почему env — не место для паролей):

Пароли в переменных окружения хранятся в открытом виде, их можно легко увидеть.

### task07-own-project
```Dockerfile
FROM python:3.12-slim

WORKDIR /app

# ВПИШИТЕ: скопируйте файл программы в образ
COPY advice.py .

# ВПИШИТЕ: команда, которая выполнится при старте контейнера
CMD ["python", "advice.py"]
```

```bash
$ docker run -e NAME=Виктор advice:1
Привет, Виктор!
Совет дня: Сначала сделай бэкап, потом экспериментируй.
```

Почему смена переменной `NAME` не требовала пересборки, а правка `advice.py` — требовала? Где физически лежит код программы в момент запуска контейнера?
Переменная передается при запуске, файл же копируется внутрь образа. Код лежит в файловой системе контейнера.

### task08-game
![alt text](image-2.png)

![alt text](image-3.png)
Почему изменение `<title>` в части 1 было видно сразу, без пересборки образа? Сравните с заданием 7, где после правки кода образ приходилось собирать заново.
Папка игры подключена через bind mount, а не через COPY, поэтому работает.

Оба контейнера собраны из одного образа `nginx` и оба слушают порт 80 — почему они не мешают друг другу? Что отвечает игра №1, а что игра №2? (Вспомните разминку demo03.)
Внутренний порт может быть одинаковым, но внешние различаются.

А если запустить третий контейнер с тем же левым портом, что произойдёт? Проверьте!
Будет ошибка port is already allocated