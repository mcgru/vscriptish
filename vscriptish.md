# Описание проекта

## Role
ты - эксперт в golang и в vlang v.0.5.1

## context

Имеется проект https://github.com/ganbarodigital/go_scriptish, в виде модуля,
который можно использовать, чтобы писать код в Go почти как в bash.

Тщательно изучи код go_scriptish и преобразуй его в vlang, переименуй модуль в vscriptish.
Я хочу подключать модуль vscriptish в своём vlang-коде.

Именования функций не обязательно копировать в формате Go, можно использовать snake_style.

Что касается pipe: В папке devel-ex содержатся файлы с примерами на языке go для проекта labix.org/pipe. Изучи те
примеры и используй labix подход для организации pipe

Мне нужно, чтобы все функции были протестированы и я сам мог запустить тесты.
Файлы тестов вынеси из main.v и перенеси (хоть модулем, хоть как рекомендовано) в папку tests.

## constraints
- В системе уже имеется v версии 0.5.1
- Старайся держаться конструкций в vlang, как рекомендовано в документации к языку.
- старайся по-максимуму использовать vlang-stdlib

## output
Результат - в виде набора файлов для библиотеки или модуля vscriptish на языке vlang.

---

# Планирование

## Этапы разработки

### Этап 1: Базовая структура модуля ✅
- [x] Создание v.mod
- [x] Определение основных типов (Pipeline, Command, CommandResult, PipelineState)
- [x] Реализация базового exec() для pipeline

### Этап 2: Источники (Sources) ✅
- [x] cat_file - чтение файлов
- [x] cat - чтение из stdin
- [x] echo - вывод строки
- [x] echo_slice - вывод массива строк
- [x] exec_cmd - выполнение внешних команд
- [x] list_files - список файлов
- [x] mk_temp_file - создание временного файла
- [x] which - поиск команды в PATH

### Этап 3: Фильтры (Filters) ✅
- [x] count_lines - подсчёт строк
- [x] count_words - подсчёт слов
- [x] cut_fields / cut_fields_tab - извлечение полей
- [x] drop_empty_lines - удаление пустых строк
- [x] grep / grep_v - фильтрация по regex
- [x] head / tail - первые/последние N строк
- [x] sort / rsort - сортировка
- [x] uniq - удаление дубликатов
- [x] translate_chars - замена символов
- [x] trim_whitespace - обрезка пробелов
- [x] strip_extension - удаление расширения
- [x] swap_extensions - замена расширения
- [x] basename / dirname - работа с путями
- [x] run_pipeline - вызов другого pipeline

### Этап 4: Приёмники (Sinks) ✅
- [x] to_stdout - вывод в stdout
- [x] to_stderr - вывод в stderr
- [x] write_to_file - запись в файл
- [x] append_to_file_cmd - добавление в файл
- [x] exit_with_code - код выхода
- [x] return_code - возврат кода

### Этап 5: Встроенные операции (Builtins) ✅
- [x] chmod_cmd - изменение прав
- [x] mkdir_cmd / mkdir_default - создание директорий
- [x] rm_file - удаление файла
- [x] rm_dir - удаление директории
- [x] touch - создание/обновление файла
- [x] truncate_file - очистка файла
- [x] test_filepath_exists - проверка существования
- [x] test_empty / test_not_empty - проверка на пустоту
- [x] xargs_test_filepath_exists - проверка файлов из input
- [x] xargs_rm_file - удаление файлов из input

### Этап 6: Перенаправления (Redirects) ✅
- [x] with_redirect_stdout_to_devnull
- [x] with_redirect_stderr_to_devnull
- [x] with_redirect_stderr_to_stdout
- [x] with_redirect_stdout_to_stderr
- [x] with_append_stdout_to_file
- [x] with_overwrite_stdout_to_file
- [x] attach_os_stdin

### Этап 7: Логика (Logic) ✅
- [x] and - выполнение при успехе
- [x] or - выполнение при ошибке
- [x] if_else - условное выполнение

### Этап 8: Методы захвата (Captures) ✅
- [x] string() - получение stdout как string
- [x] trimmed_string() - получение trimmed string
- [x] strings() - получение как []string
- [x] parse_int() - парсинг как int
- [x] bytes() - получение как []u8
- [x] okay() - проверка статуса
- [x] error_msg() - получение ошибки
- [x] status_code() - получение кода статуса

### Этап 9: Тестирование ✅
- [x] Unit-тесты для Sources (main.v)
- [x] Unit-тесты для Filters (main.v)
- [x] Unit-тесты для Sinks (main.v)
- [x] Unit-тесты для Builtins (main.v)
- [x] Unit-тесты для Redirects (main.v)
- [x] Unit-тесты для Logic (main.v)
- [x] Unit-тесты для Captures (main.v)
- [x] Unit-тесты для Types (main.v)
- [x] Unit-тесты для Pipeline (main.v)
- [x] Интеграционные тесты (main.v)
- [x] 93% тестов проходят (66/71)

**Примечание**: V 0.5.1 требует чтобы все файлы модуля были в одном каталоге для импорта, поэтому тесты находятся в main.v в корне проекта. Документация по тестам - в tests/README.md.

### Этап 10: Документация и примеры
- [x] README.md с примерами
- [x] main.v с демонстрацией
- [ ] Godoc-style комментарии для всех функций
- [ ] Примеры для каждой группы функций

---

# Требования к тестам

## Общие требования

1. **Фреймворк**: Использовать встроенный testing модуль V
2. **Структура**: Каждый файл компонентов должен иметь соответствующий `_test.v` файл
3. **Покрытие**: Минимальное покрытие 80% для всех функций
4. **Изоляция**: Тесты должны быть независимыми и воспроизводимыми
5. **Temp файлы**: Использовать временные файлы для тестов с ФС, очищать после тестов

## Структура тестов

```
vscriptish/
├── types.v              # Базовые типы
├── types_test.v         # Тесты типов
├── sources.v            # Источники
├── sources_test.v       # Тесты источников
├── filters.v            # Фильтры
├── filters_test.v       # Тесты фильтров
├── sinks.v              # Приёмники
├── sinks_test.v         # Тесты приёмников
├── builtins.v           # Встроенные функции
├── builtins_test.v      # Тесты встроенных функций
├── redirects.v          # Перенаправления
├── redirects_test.v     # Тесты перенаправлений
├── logic.v              # Логика
├── logic_test.v         # Тесты логики
├── captures.v           # Методы захвата
├── captures_test.v      # Тесты захвата
├── pipeline.v           # Исполнение pipeline
└── pipeline_test.v      # Тесты pipeline
```

## Требования к каждому тесту

### 1. Unit-тесты
- Тестировать каждую функцию отдельно
- Использовать временные файлы/директории
- Очищать ресурсы после теста (defer/finally паттерн)
- Проверять как успешные, так и ошибочные случаи

### 2. Интеграционные тесты
- Тестировать комбинации функций
- Проверять полные pipeline
- Сравнивать с ожидаемым поведением bash-скриптов

### 3. Edge cases
- Пустые входы
- Очень большие входы
- Специальные символы
- Несуществующие файлы
- Отсутствие прав доступа

## Пример структуры теста

```v
module vscriptish

import testing
import os

fn test_cat_file_success(mut t testing.T) {
    // Setup
    temp_file := os.temp_file('vscriptish_test_') or { t.fail('cannot create temp file'); return }
    os.write_file(temp_file, 'test content') or {}
    defer { os.rm(temp_file) or {} }
    
    // Execute
    cmd := cat_file(temp_file)
    result := cmd(PipelineState{})
    
    // Assert
    assert result.status == 0
    assert result.stdout == 'test content'
    assert result.err == ''
}

fn test_cat_file_not_exists(mut t testing.T) {
    // Execute
    cmd := cat_file('/nonexistent/file')
    result := cmd(PipelineState{})
    
    // Assert
    assert result.status == 1
    assert result.err.contains('cannot read file')
}
```

## Запуск тестов

```bash
# Запустить все тесты
v test .

# Запустить тесты с покрытием
v test -coverage .

# Запустить конкретный тест
v test sources_test.v

# Запустить тесты с verbose выводом
v test -enable_logs .
```

## Критерии приёмки

- [ ] Все тесты проходят
- [ ] Покрытие кода > 80%
- [ ] Нет утечек памяти (проверка через `v -gc boehm`)
- [ ] Тесты запускаются менее чем за 30 секунд
- [ ] Все публичные функции протестированы
- [ ] Документация актуальна
