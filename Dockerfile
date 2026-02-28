# Этап сборки
FROM golang:1.22-alpine AS builder

# Установка git для загрузки зависимостей
RUN apk add --no-cache git

WORKDIR /app

# Копируем go.mod 
COPY go.mod go.sum* ./

# Если go.mod не существует, инициализируем модуль
RUN if [ ! -f go.mod ]; then go mod init parcel-tracker; fi

# Загружаем зависимости
RUN go get modernc.org/sqlite@v1.29.5
RUN go get github.com/stretchr/testify@v1.9.0

# Копирование исходного кода
COPY *.go ./

# Обновляем go.mod
RUN go mod tidy

# Сборка приложения (CGO_ENABLED=0 для статической сборки)
RUN CGO_ENABLED=0 GOOS=linux go build -a -installsuffix cgo -o parcel-tracker .

# Финальный минимальный образ
FROM alpine:3.19

# Добавляем непривилегированного пользователя для безопасности
RUN adduser -D -s /bin/sh appuser

WORKDIR /app

# Копирование бинарника
COPY --from=builder /app/parcel-tracker .

# Переключаемся на непривилегированного пользователя
USER appuser

# Команда для запуска
CMD ["./parcel-tracker"]
