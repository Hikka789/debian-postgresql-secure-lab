#!/bin/bash

# Пути к файлам
BASELINE="/data/security/baseline.sha256"
LOG_FILE="/data/security/integrity_log.txt"

echo "=== Проверка целостности: $(date) ===" >> "$LOG_FILE"

# Проверяем, существует ли эталонный файл
if [ ! -f "$BASELINE" ]; then
    echo "ОШИБКА: Эталонный файл $BASELINE не найден!" | tee -a "$LOG_FILE"
    exit 1
fi

# Запускаем проверку (флаг -c означает check)
# Вывод команды sha256sum -c отправляем в лог
RESULT=$(sha256sum -c "$BASELINE" 2>&1)
echo "$RESULT" >> "$LOG_FILE"

# Анализируем результат: если есть слово FAILED, значит файлы изменены
if echo "$RESULT" | grep -q "FAILED"; then
    echo "🚨 ВНИМАНИЕ: Обнаружены изменения в критических файлах!" | tee -a "$LOG_FILE"
    # Здесь в будущем можно добавить отправку email или уведомление
else
    echo "✅ ВСЕ ФАЙЛЫ В ПОРЯДКЕ. Изменений нет." | tee -a "$LOG_FILE"
fi
echo "----------------------------------------" >> "$LOG_FILE"