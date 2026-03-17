# Примеры использования vscriptish

## Запуск примеров

Из-за ограничений V 0.5.1, примеры должны быть в корне проекта для импорта модуля.
Скопируйте нужный пример в корень и запустите:

```bash
cp examples/example_pipe.v .
v run example_pipe.v
```

## Пример 1: Базовый pipeline

```v
module main

import vscriptish

fn main() {
    // Подсчёт строк в файле
    line_count := vscriptish.pipe([
        vscriptish.cat_file('/etc/hosts'),
        vscriptish.count_lines(),
    ]).exec().parse_int() or { 0 }
    println('Line count: ${line_count}')
}
```

## Пример 2: Grep и count

```v
module main

import vscriptish

fn main() {
    // Поиск строк с "localhost"
    count := vscriptish.pipe([
        vscriptish.cat_file('/etc/hosts'),
        vscriptish.grep('localhost'),  // substring match
        vscriptish.count_lines(),
    ]).exec().parse_int() or { 0 }
    println('Lines with localhost: ${count}')
    
    // Или с regex
    count_regex := vscriptish.pipe([
        vscriptish.cat_file('/etc/hosts'),
        vscriptish.grep_r('local.*st'),  // full regex
        vscriptish.count_lines(),
    ]).exec().parse_int() or { 0 }
    println('Lines matching regex: ${count_regex}')
}
```

## Пример 3: Обработка ошибок с or

```v
module main

import vscriptish

fn main() {
    // or выполняется если предыдущая команда вернула ошибку
    vscriptish.exec_list([
        vscriptish.test_filepath_exists('/nonexistent/file'),
        vscriptish.or(vscriptish.echo('File not found, continuing...')),
    ])
}
```

## Пример 4: Обработка ошибок с and

```v
module main

import vscriptish

fn main() {
    // and выполняется только если предыдущая команда успешна
    vscriptish.exec_list([
        vscriptish.test_filepath_exists('/etc/hosts'),
        vscriptish.and(vscriptish.echo('File exists!')),
    ])
}
```

## Пример 5: Строковые редиректы

```v
module main

import vscriptish

fn main() {
    // Bash-like редиректы
    mut p := vscriptish.pipe([
        vscriptish.exec_cmd('noisy-command'),
    ])
    
    // 2>&1 - stderr to stdout
    p = vscriptish.with_redirect(p, '2>&1')
    
    // 2>/dev/null - discard stderr
    p = vscriptish.with_redirect(p, '2>/dev/null')
    
    // >file - overwrite file
    p = vscriptish.with_redirect(p, '>output.txt')
    
    // >>file - append to file
    p = vscriptish.with_redirect(p, '>>log.txt')
    
    p.exec()
}
```

## Пример 6: sed

```v
module main

import vscriptish

fn main() {
    // Замена текста
    result := vscriptish.pipe([
        vscriptish.echo('hello world'),
        vscriptish.sed('s/world/Vlang/'),
    ]).exec().string()
    println(result)  // hello Vlang
    
    // Global замена
    result_g := vscriptish.pipe([
        vscriptish.echo('foo bar foo'),
        vscriptish.sed('s/foo/XXX/g'),
    ]).exec().string()
    println(result_g)  // XXX bar XXX
}
```

## Пример 7: tr

```v
module main

import vscriptish

fn main() {
    // Транслитерация
    result := vscriptish.pipe([
        vscriptish.echo('hello'),
        vscriptish.tr('o', '0'),
    ]).exec().string()
    println(result)  // hell0
    
    // Удаление символов (-d flag)
    result_d := vscriptish.pipe([
        vscriptish.echo('hello'),
        vscriptish.tr('aeiou', '', '-d'),
    ]).exec().string()
    println(result_d)  // hll
}
```

## Пример 8: Запуск другого pipeline

```v
module main

import vscriptish

fn main() {
    // Создаём sub-pipeline
    filter_hello := vscriptish.pipe([
        vscriptish.grep_r('hello'),
    ])
    
    // Используем в другом pipeline
    result := vscriptish.pipe([
        vscriptish.echo('hello world\nfoo bar\nhello again'),
        vscriptish.run_pipeline(filter_hello),
    ]).exec().strings()
    
    println(result)  // ['hello world', 'hello again']
}
```
