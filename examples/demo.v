// vscriptish pipe demo - различные примеры использования
// Запуск: mv main.v _main.v && v run demo.v && mv _main.v main.v

module main

import vscriptish
import os

fn print_header(title string) {
	println('')
	println('============================================================')
	println(title)
	println('============================================================')
}

fn main() {
	print_header('Кейс 1: Подсчёт строк в /etc/hosts')
	line_count := vscriptish.pipe([
		vscriptish.cat_file('/etc/hosts'),
		vscriptish.count_lines(),
	]).exec().parse_int() or { 0 }
	println('Строк в /etc/hosts: ${line_count}')

	print_header('Кейс 2: Поиск строк с "localhost"')
	result := vscriptish.pipe([
		vscriptish.cat_file('/etc/hosts'),
		vscriptish.grep('localhost'),
	]).exec().string()
	if result.trim_space() != '' {
		println('Найдено:')
		println(result)
	}

	print_header('Кейс 3: Grep с regex')
	result_regex := vscriptish.pipe([
		vscriptish.cat_file('/etc/hosts'),
		vscriptish.grep_r('local.*st'),
	]).exec().string()
	println('Результат: ${result_regex.trim_space()}')

	print_header('Кейс 4: Удаление дубликатов')
	dup_count := vscriptish.pipe([
		vscriptish.echo_slice(['apple', 'banana', 'apple', 'cherry']),
		vscriptish.sort(),
		vscriptish.uniq(),
		vscriptish.count_lines(),
	]).exec().parse_int() or { 0 }
	println('Уникальных элементов: ${dup_count}')

	print_header('Кейс 5: Обработка ошибок (or_fn)')
	vscriptish.exec_list([
		vscriptish.test_filepath_exists('/nonexistent'),
		vscriptish.or_fn(vscriptish.echo('Файл не найден')),
	])

	print_header('Кейс 6: Успешная проверка (and_fn)')
	vscriptish.exec_list([
		vscriptish.test_filepath_exists('/etc/hosts'),
		vscriptish.and_fn(vscriptish.echo('Файл существует!')),
	])

	print_header('Кейс 7: Строковые редиректы')
	mut p := vscriptish.pipe([vscriptish.echo('test')])
	p = vscriptish.with_redirect(p, '2>&1')
	println('with_redirect(p, "2>&1"): OK')

	print_header('Кейс 8: sed - замена текста')
	sed_result := vscriptish.pipe([
		vscriptish.echo('hello world'),
		vscriptish.sed('s/world/Vlang/'),
	]).exec().string()
	println('Результат: "${sed_result.trim_space()}"')

	print_header('Кейс 9: tr - транслитерация')
	tr_result := vscriptish.pipe([
		vscriptish.echo('hello'),
		vscriptish.tr('o', '0'),
	]).exec().string()
	println('Результат: "${tr_result.trim_space()}"')

	print_header('Кейс 10: head и tail')
	head_result := vscriptish.pipe([
		vscriptish.echo_slice(['1', '2', '3', '4', '5']),
		vscriptish.head(2),
	]).exec().strings()
	println('head(2): ${head_result}')

	print_header('Все кейсы выполнены!')
}
