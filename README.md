# Генпланы России

https://genplan-maps.ru/

# Разворачивание Docker-контейнера

```bash
cd genplan-maps
docker build -t genplan-maps .
docker run -d -v "$PWD":/usr/src/app -p 443:8001 genplan-maps
```

# Локальный запуск приложения

## Установка зависимостей на macOS

```bash
brew install postgresql
pip3 install -r requirements.txt
```

Запустить сервер для раздачи тайлов:

```bash
cd local-maps
python3 -m http.server 8001
```

В папке local-maps должны быть карты (папки с тайлами). Пример структуры папок:

    local-maps
        genplan-maps
            kazan
            krasnodar
            ...

Пример структуры папки с тайлами и инструмент для нарезки изображения на тайлы смотрите в проекте [large-image-viewer](https://github.com/bravikov/large-image-viewer).

Перед дальнейшим запуском приложения нужно настроить окружение:

```bash
cd genplan-maps
source .local_env
```

В .local_env нужно указать свой IP-адрес в MAPS_STORAGE.

Запустить приложение:

```bash
cd genplan-maps
gunicorn -b 127.0.0.1:8002 system.wsgi
```

Запустите браузер на той же машине, где запущено приложение и введите адрес:

```
http://localhost:8002/
```

Если ваш смартфон находится в той же локальной сети, что и машина, где запущено приложение, то можно открыть приложение в браузере на смартфоне с помощью адреса:

```
http://192.168.1.101:8002/
```

Где 192.168.1.101 — IP-адрес машины, на которой запущено приложение.

# Карты

## Публикация карт

### Настройка AWS CLI

Установите AWS CLI на macOS:

```bash
brew install awscli
aws --version
```

Создайте отдельный профиль `genplan` для доступа к Яндекс Object Storage:

```bash
aws configure --profile genplan
```

Введите значения в интерактивном диалоге:

- `AWS Access Key ID` — идентификатор статического ключа сервисного аккаунта с доступом к бакету `genplan-maps`.
- `AWS Secret Access Key` — секретная часть этого ключа.
- `Default region name` — `ru-central1`.
- `Default output format` — `json`.

AWS CLI сохранит ключи в `~/.aws/credentials`, а настройки профиля — в `~/.aws/config`. Подробнее о настройке доступа: [документация Яндекс Облака](https://yandex.cloud/ru/docs/storage/tools/aws-cli).

Проверьте доступ к бакету:

```bash
aws --profile genplan --endpoint-url=https://storage.yandexcloud.net \
  s3 ls s3://genplan-maps/
```

### Загрузка карт

Из папки, содержащей `local-maps`, выполните:

```bash
cd local-maps/genplan-maps

aws --profile genplan --endpoint-url=https://storage.yandexcloud.net \
  s3 sync kazan-maps-2024 s3://genplan-maps/kazan-maps-2024 \
  --exclude '*' \
  --include '*.png' \
  --include '*.js' \
  && echo 'OK' \
  || echo 'FAILED' >&2
```

# Разработка

Сайт сделан на Django.

Движок карты написан на JavaScript. Движок расположен в папке genplan/static/engine.
