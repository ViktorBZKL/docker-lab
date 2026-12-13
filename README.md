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