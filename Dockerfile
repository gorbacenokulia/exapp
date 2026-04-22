# --- ЭТАП 1: Сборка (Build stage) ---
# Используем легкий образ Alpine
FROM node:16-alpine AS build-stage

# Указываем рабочую директорию
WORKDIR /usr/src/app

# Копируем только файлы со списками библиотек
COPY package*.json ./

# Устанавливаем библиотеки и очищаем кэш npm для экономии места
RUN npm install && npm cache clean --force

# Копируем остальной исходный код (index.js и т.д.)
COPY . .

# --- ЭТАП 2: Финальный образ (Production stage) ---
FROM node:16-alpine

WORKDIR /usr/src/app

# Из первого этапа забираем ТОЛЬКО установленные модули и код
COPY --from=build-stage /usr/src/app /usr/src/app

# УПРАЖНЕНИЕ 3.5: Безопасность (не-root пользователь)
# В образе node:alpine уже есть встроенный пользователь 'node', 
# но мы настроим права доступа для безопасности
RUN chown -R node:node /usr/src/app

# Переключаемся на обычного пользователя вместо root
USER node

# Открываем порт (тот, что указан в вашем index.js)
EXPOSE 8080

# Запускаем приложение
CMD ["npm", "start"]
