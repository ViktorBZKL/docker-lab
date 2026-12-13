# Разминка 5. Банк без сейфа

**Повторяем за преподавателем.**

## Шаг 1. Откройте «банк» и положите деньги

```bash
docker run -d --name bank <ВПИШИТЕ лёгкий образ> sleep 300
docker exec bank sh -c 'echo "1000 рублей" > /account.txt'
docker exec bank cat /account.txt
```

Данные на месте.

## Шаг 2. «Переустановите банк»

```bash
docker rm -f bank
docker run -d --name bank <тот же образ> sleep 300
docker exec bank cat /account.txt
```

Что случилось с деньгами?!

## Шаг 3. Почините вместе с преподавателем — теперь с сейфом

```bash
docker volume create <ВПИШИТЕ имя тома>
docker rm -f bank
docker run -d --name bank -v <ВПИШИТЕ имя тома>:/data <образ> sleep 300
docker exec bank sh -c 'echo "1000 рублей" > /data/account.txt'
docker rm -f bank
docker run -d --name bank -v <ВПИШИТЕ имя тома>:/data <образ> sleep 300
docker exec bank cat /data/account.txt
```

Деньги на месте?

Уберите: `docker rm -f bank` и `docker volume rm <имя тома>`.

**Вопрос письменно:** куда исчез файл в шаге 2 и почему в шаге 3
он пережил удаление контейнера? Одной фразой: чем том отличается
от «файловой системы контейнера»?
