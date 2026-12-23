&НаСервере
Процедура ПриСозданииНаСервере(Отказ, СтандартнаяОбработка)

	Если Параметры.Свойство("Номенклатура") Тогда
		Объект.Номенклатура = Параметры.Номенклатура;
		ЗаполнитьДанныеИзНоменклатуры();
	КонецЕсли;

КонецПроцедуры


&НаСервере
Процедура ЗаполнитьДанныеИзНоменклатуры()

	Если НЕ ЗначениеЗаполнено(Объект.Номенклатура) Тогда
		Объект.Штрихкод = "";
		Объект.АртикулПроизводителя = "";
		Возврат;
	КонецЕсли;

	Попытка
		НомОбъект = Объект.Номенклатура.ПолучитьОбъект();
	Исключение
		Объект.Штрихкод = "";
		Объект.АртикулПроизводителя = "";
		Возврат;
	КонецПопытки;

	Попытка
		Объект.Штрихкод = СтрокаБезопасно(НомОбъект.Штрихкод);
	Исключение
		Объект.Штрихкод = "";
	КонецПопытки;

	Попытка
		Объект.АртикулПроизводителя = СтрокаБезопасно(НомОбъект.АртикулПроизводителя);
	Исключение
		Объект.АртикулПроизводителя = "";
	КонецПопытки;

КонецПроцедуры


&НаКлиенте
Процедура Сгенерировать(Команда)

	ПутьКФайлу = СформироватьФайлШтрихкодаНаСервере();

	Если ПустаяСтрока(ПутьКФайлу) Тогда
		Сообщить("Не удалось сформировать файл со штрихкодом.");
		Возврат;
	КонецЕсли;

	Попытка
		ЗапуститьПриложение(ПутьКФайлу);
	Исключение
		Сообщить("Файл создан, но не удалось открыть автоматически: " + ОписаниеОшибки());
	КонецПопытки;

КонецПроцедуры


&НаСервере
Функция СформироватьФайлШтрихкодаНаСервере()

	ШтрихкодСтрокой = ОставитьТолькоЦифры(Объект.Штрихкод);

	Если ПустаяСтрока(ШтрихкодСтрокой) Тогда
		Сообщить("Штрихкод не заполнен.");
		Возврат "";
	КонецЕсли;

	Если СтрДлина(ШтрихкодСтрокой) < 12 Тогда
		Сообщить("Штрихкод должен содержать минимум 12 цифр.");
		Возврат "";
	КонецЕсли;

	Если СтрДлина(ШтрихкодСтрокой) > 13 Тогда
		ШтрихкодСтрокой = Лев(ШтрихкодСтрокой, 13);
	КонецЕсли;

	Если СтрДлина(ШтрихкодСтрокой) = 12 Тогда
		КонтрольнаяЦифра = РассчитатьКонтрольнуюЦифруEAN13(ШтрихкодСтрокой);
		ШтрихкодСтрокой = ШтрихкодСтрокой + Строка(КонтрольнаяЦифра);
	Иначе
		Код12 = Лев(ШтрихкодСтрокой, 12);
		КонтрольнаяЦифра = РассчитатьКонтрольнуюЦифруEAN13(Код12);
		ШтрихкодСтрокой = Код12 + Строка(КонтрольнаяЦифра);
	КонецЕсли;

	Объект.Штрихкод = ШтрихкодСтрокой;

	HTML = СформироватьПолныйHTMLИнтерфейс(
		ШтрихкодСтрокой,
		Объект.Номенклатура,
		Объект.АртикулПроизводителя
	);

	ПутьКФайлу = ПолучитьИмяВременногоФайла(".html");

	Попытка
		Запись = Новый ЗаписьТекста(ПутьКФайлу, КодировкаТекста.UTF8);
		Запись.Записать(HTML);
		Запись.Закрыть();
	Исключение
		Сообщить("Ошибка записи HTML-файла: " + ОписаниеОшибки());
		Возврат "";
	КонецПопытки;

	Возврат ПутьКФайлу;

КонецФункции


&НаСервереБезКонтекста
Функция СформироватьПолныйHTMLИнтерфейс(КодEAN13, Номенклатура, АртикулПроизводителя) Экспорт

	НаименованиеТовара = "";
	Если ЗначениеЗаполнено(Номенклатура) Тогда
		Попытка
			НаименованиеТовара = Строка(Номенклатура);
		Исключение
			НаименованиеТовара = "";
		КонецПопытки;
	КонецЕсли;

	Артикул = СтрокаБезопасно(АртикулПроизводителя);

	Биты = ПолучитьБитыEAN13(КодEAN13);
	SVG = СформироватьSVGШтрихкодаEAN13(Биты, КодEAN13);

	JSНаименование = ЭкранироватьJS(НаименованиеТовара);
	JSАртикул = ЭкранироватьJS(Артикул);
	JSШтрихкод = ЭкранироватьJS(КодEAN13);
	JSSVG = ЭкранироватьJS(SVG);

	HTML = "";

	HTML = HTML + "<!DOCTYPE html>";
	HTML = HTML + "<html lang='ru'>";
	HTML = HTML + "<head>";
	HTML = HTML + "<meta charset='utf-8'>";
	HTML = HTML + "<meta name='viewport' content='width=device-width, initial-scale=1'>";
	HTML = HTML + "<title>Генератор этикеток</title>";
	HTML = HTML + "<style>";
	HTML = HTML + "body{margin:0;padding:0;background:#f4f6f8;font-family:Arial,sans-serif;color:#1f2937;}";
	HTML = HTML + ".page{max-width:1200px;margin:0 auto;padding:24px;}";
	HTML = HTML + ".panel{background:#ffffff;border:1px solid #dbe3ea;border-radius:14px;overflow:hidden;box-shadow:0 2px 12px rgba(0,0,0,0.06);}";
	HTML = HTML + ".header{background:#1f4e79;color:#ffffff;padding:22px 28px;}";
	HTML = HTML + ".headerTitle{font-size:28px;font-weight:bold;margin:0 0 6px 0;}";
	HTML = HTML + ".headerSub{font-size:14px;opacity:0.95;}";
	HTML = HTML + ".content{padding:24px;}";
	HTML = HTML + ".grid{display:grid;grid-template-columns:320px 1fr;gap:20px;align-items:start;}";
	HTML = HTML + ".card{background:#f8fafc;border:1px solid #e5ebf0;border-radius:12px;padding:16px;}";
	HTML = HTML + ".cardTitle{font-size:18px;font-weight:bold;margin-bottom:14px;color:#1f4e79;}";
	HTML = HTML + ".field{margin-bottom:12px;}";
	HTML = HTML + ".field label{display:block;font-size:13px;color:#475569;margin-bottom:6px;}";
	HTML = HTML + ".field input[type=text],.field input[type=number]{width:100%;box-sizing:border-box;padding:10px 12px;border:1px solid #cfd8e3;border-radius:10px;font-size:14px;background:#ffffff;}";
	HTML = HTML + ".check{display:flex;align-items:center;gap:8px;margin:8px 0;font-size:14px;color:#334155;}";
	HTML = HTML + ".btns{display:flex;gap:10px;flex-wrap:wrap;margin-top:16px;}";
	HTML = HTML + ".btn{padding:11px 16px;border:none;border-radius:10px;font-size:14px;cursor:pointer;background:#1f4e79;color:#ffffff;}";
	HTML = HTML + ".btnSecondary{background:#64748b;color:#ffffff;}";
	HTML = HTML + ".btnLight{background:#e5ebf0;color:#111827;}";
	HTML = HTML + ".previewWrap{background:#ffffff;border:1px dashed #cbd5e1;border-radius:12px;padding:16px;min-height:420px;}";
	HTML = HTML + ".labels{display:flex;flex-wrap:wrap;gap:16px;align-items:flex-start;}";
	HTML = HTML + ".label{width:320px;background:#ffffff;border:1px solid #d1d5db;border-radius:10px;padding:12px;box-sizing:border-box;page-break-inside:avoid;}";
	HTML = HTML + ".labelName{font-size:15px;font-weight:bold;text-align:center;margin-bottom:8px;min-height:36px;color:#1f2937;}";
	HTML = HTML + ".labelArticle{font-size:13px;color:#4b5563;text-align:center;margin-top:8px;}";
	HTML = HTML + ".labelCode{font-size:14px;text-align:center;margin-top:8px;letter-spacing:1px;color:#111827;}";
	HTML = HTML + ".footer{margin-top:24px;padding:16px 24px;border-top:1px solid #e5ebf0;background:#f8fafc;color:#475569;font-size:13px;text-align:center;}";
	HTML = HTML + ".meta{font-size:13px;color:#64748b;margin-top:12px;line-height:1.6;}";
	HTML = HTML + "@media print{body{background:#ffffff;} .no-print{display:none !important;} .page{max-width:none;padding:0;} .panel{border:none;box-shadow:none;} .content{padding:0;} .previewWrap{border:none;padding:0;} .labels{gap:8px;} .label{margin:0;border:1px solid #999999;}}";
	HTML = HTML + "</style>";
	HTML = HTML + "</head>";
	HTML = HTML + "<body>";

	HTML = HTML + "<div class='page'>";
	HTML = HTML + "<div class='panel'>";

	HTML = HTML + "<div class='header no-print'>";
	HTML = HTML + "<div class='headerTitle'>Генератор этикеток</div>";
	HTML = HTML + "<div class='headerSub'>Формирование штрихкодов EAN-13 для печати и сохранения</div>";
	HTML = HTML + "</div>";

	HTML = HTML + "<div class='content'>";
	HTML = HTML + "<div class='grid'>";

	HTML = HTML + "<div class='card no-print'>";
	HTML = HTML + "<div class='cardTitle'>Параметры</div>";

	HTML = HTML + "<div class='field'>";
	HTML = HTML + "<label>Наименование</label>";
	HTML = HTML + "<input type='text' id='nameInput' value='" + ЭкранироватьHTML(НаименованиеТовара) + "'>";
	HTML = HTML + "</div>";

	HTML = HTML + "<div class='field'>";
	HTML = HTML + "<label>Артикул производителя</label>";
	HTML = HTML + "<input type='text' id='articleInput' value='" + ЭкранироватьHTML(Артикул) + "'>";
	HTML = HTML + "</div>";

	HTML = HTML + "<div class='field'>";
	HTML = HTML + "<label>Штрихкод EAN-13</label>";
	HTML = HTML + "<input type='text' id='barcodeInput' value='" + ЭкранироватьHTML(КодEAN13) + "' readonly>";
	HTML = HTML + "</div>";

	HTML = HTML + "<div class='field'>";
	HTML = HTML + "<label>Количество этикеток</label>";
	HTML = HTML + "<input type='number' id='countInput' value='1' min='1' max='100'>";
	HTML = HTML + "</div>";

	HTML = HTML + "<label class='check'><input type='checkbox' id='showName' checked>Показывать наименование</label>";
	HTML = HTML + "<label class='check'><input type='checkbox' id='showArticle' checked>Показывать артикул</label>";
	HTML = HTML + "<label class='check'><input type='checkbox' id='showCode' checked>Показывать цифры штрихкода</label>";

	HTML = HTML + "<div class='btns'>";
	HTML = HTML + "<button class='btn' onclick='renderLabels()'>Обновить</button>";
	HTML = HTML + "<button class='btn btnSecondary' onclick='window.print()'>Печать</button>";
	HTML = HTML + "<button class='btn btnLight' onclick='saveSvg()'>Сохранить SVG</button>";
	HTML = HTML + "<button class='btn btnLight' onclick='saveHtml()'>Сохранить HTML</button>";
	HTML = HTML + "</div>";

	HTML = HTML + "<div class='meta'>Можно менять количество этикеток и состав подписи перед печатью. Штрихкод уже приведен к корректному формату EAN-13.</div>";
	HTML = HTML + "</div>";

	HTML = HTML + "<div class='card'>";
	HTML = HTML + "<div class='cardTitle no-print'>Предпросмотр</div>";
	HTML = HTML + "<div class='previewWrap'>";
	HTML = HTML + "<div id='labelsContainer' class='labels'></div>";
	HTML = HTML + "</div>";
	HTML = HTML + "</div>";

	HTML = HTML + "</div>";
	HTML = HTML + "</div>";

	HTML = HTML + "<div class='footer'>";
	HTML = HTML + "Все права защищены &copy; ООО &quot;НОЙТЭК ЛОДЖИСТИКС РУС&quot;";
	HTML = HTML + "</div>";

	HTML = HTML + "</div>";
	HTML = HTML + "</div>";

	HTML = HTML + "<script>";
	HTML = HTML + "var baseData = {};";
	HTML = HTML + "baseData.name = '" + JSНаименование + "';";
	HTML = HTML + "baseData.article = '" + JSАртикул + "';";
	HTML = HTML + "baseData.barcode = '" + JSШтрихкод + "';";
	HTML = HTML + "baseData.svg = '" + JSSVG + "';";

	HTML = HTML + "function escapeHtml(text){";
	HTML = HTML + "var s = String(text);";
	HTML = HTML + "s = s.split('&').join('&amp;');";
	HTML = HTML + "s = s.split('<').join('&lt;');";
	HTML = HTML + "s = s.split('>').join('&gt;');";
	HTML = HTML + "s = s.split('""').join('&quot;');";
	HTML = HTML + "return s;";
	HTML = HTML + "}";

	HTML = HTML + "function makeLabel(name, article, barcode, svg, showName, showArticle, showCode){";
	HTML = HTML + "var html = '';";
	HTML = HTML + "html += '<div class=""label"">';";
	HTML = HTML + "if(showName){ html += '<div class=""labelName"">' + escapeHtml(name) + '</div>'; }";
	HTML = HTML + "html += svg;";
	HTML = HTML + "if(showArticle){ html += '<div class=""labelArticle"">Артикул: ' + escapeHtml(article) + '</div>'; }";
	HTML = HTML + "if(showCode){ html += '<div class=""labelCode"">' + escapeHtml(barcode) + '</div>'; }";
	HTML = HTML + "html += '</div>';";

	HTML = HTML + "return html;";
	HTML = HTML + "}";

	HTML = HTML + "function renderLabels(){";
	HTML = HTML + "var name = document.getElementById('nameInput').value || '';";
	HTML = HTML + "var article = document.getElementById('articleInput').value || '';";
	HTML = HTML + "var barcode = document.getElementById('barcodeInput').value || '';";
	HTML = HTML + "var count = parseInt(document.getElementById('countInput').value || '1', 10);";
	HTML = HTML + "if(isNaN(count) || count < 1){ count = 1; }";
	HTML = HTML + "if(count > 100){ count = 100; document.getElementById('countInput').value = '100'; }";
	HTML = HTML + "var showName = document.getElementById('showName').checked;";
	HTML = HTML + "var showArticle = document.getElementById('showArticle').checked;";
	HTML = HTML + "var showCode = document.getElementById('showCode').checked;";
	HTML = HTML + "var result = '';";
	HTML = HTML + "for(var i = 0; i < count; i++){";
	HTML = HTML + "result = result + makeLabel(name, article, barcode, baseData.svg, showName, showArticle, showCode);";
	HTML = HTML + "}";
	HTML = HTML + "document.getElementById('labelsContainer').innerHTML = result;";
	HTML = HTML + "}";

	HTML = HTML + "function saveSvg(){";
	HTML = HTML + "var blob = new Blob([baseData.svg], {type:'image/svg+xml;charset=utf-8'});";
	HTML = HTML + "var url = URL.createObjectURL(blob);";
	HTML = HTML + "var a = document.createElement('a');";
	HTML = HTML + "a.href = url;";
	HTML = HTML + "a.download = 'barcode_' + baseData.barcode + '.svg';";
	HTML = HTML + "document.body.appendChild(a);";
	HTML = HTML + "a.click();";
	HTML = HTML + "document.body.removeChild(a);";
	HTML = HTML + "URL.revokeObjectURL(url);";
	HTML = HTML + "}";

	HTML = HTML + "function saveHtml(){";
	HTML = HTML + "var htmlText = '<!DOCTYPE html>' + document.documentElement.outerHTML;";
	HTML = HTML + "var blob = new Blob([htmlText], {type:'text/html;charset=utf-8'});";
	HTML = HTML + "var url = URL.createObjectURL(blob);";
	HTML = HTML + "var a = document.createElement('a');";
	HTML = HTML + "a.href = url;";
	HTML = HTML + "a.download = 'labels_' + baseData.barcode + '.html';";
	HTML = HTML + "document.body.appendChild(a);";
	HTML = HTML + "a.click();";
	HTML = HTML + "document.body.removeChild(a);";
	HTML = HTML + "URL.revokeObjectURL(url);";
	HTML = HTML + "}";

	HTML = HTML + "renderLabels();";
	HTML = HTML + "</script>";

	HTML = HTML + "</body>";
	HTML = HTML + "</html>";

	Возврат HTML;

КонецФункции


&НаСервереБезКонтекста
Функция ПолучитьБитыEAN13(КодEAN13) Экспорт

	ЛевоA = Новый Соответствие;
	ЛевоB = Новый Соответствие;
	ПравоC = Новый Соответствие;
	Паритеты = Новый Соответствие;

	ЛевоA.Вставить("0", "0001101");
	ЛевоA.Вставить("1", "0011001");
	ЛевоA.Вставить("2", "0010011");
	ЛевоA.Вставить("3", "0111101");
	ЛевоA.Вставить("4", "0100011");
	ЛевоA.Вставить("5", "0110001");
	ЛевоA.Вставить("6", "0101111");
	ЛевоA.Вставить("7", "0111011");
	ЛевоA.Вставить("8", "0110111");
	ЛевоA.Вставить("9", "0001011");

	ЛевоB.Вставить("0", "0100111");
	ЛевоB.Вставить("1", "0110011");
	ЛевоB.Вставить("2", "0011011");
	ЛевоB.Вставить("3", "0100001");
	ЛевоB.Вставить("4", "0011101");
	ЛевоB.Вставить("5", "0111001");
	ЛевоB.Вставить("6", "0000101");
	ЛевоB.Вставить("7", "0010001");
	ЛевоB.Вставить("8", "0001001");
	ЛевоB.Вставить("9", "0010111");

	ПравоC.Вставить("0", "1110010");
	ПравоC.Вставить("1", "1100110");
	ПравоC.Вставить("2", "1101100");
	ПравоC.Вставить("3", "1000010");
	ПравоC.Вставить("4", "1011100");
	ПравоC.Вставить("5", "1001110");
	ПравоC.Вставить("6", "1010000");
	ПравоC.Вставить("7", "1000100");
	ПравоC.Вставить("8", "1001000");
	ПравоC.Вставить("9", "1110100");

	Паритеты.Вставить("0", "AAAAAA");
	Паритеты.Вставить("1", "AABABB");
	Паритеты.Вставить("2", "AABBAB");
	Паритеты.Вставить("3", "AABBBA");
	Паритеты.Вставить("4", "ABAABB");
	Паритеты.Вставить("5", "ABBAAB");
	Паритеты.Вставить("6", "ABBBAA");
	Паритеты.Вставить("7", "ABABAB");
	Паритеты.Вставить("8", "ABABBA");
	Паритеты.Вставить("9", "ABBABA");

	ПерваяЦифра = Сред(КодEAN13, 1, 1);
	Паритет = Паритеты.Получить(ПерваяЦифра);

	Биты = "101";

	Для Индекс = 2 По 7 Цикл
		Цифра = Сред(КодEAN13, Индекс, 1);
		ТипКодирования = Сред(Паритет, Индекс - 1, 1);

		Если ТипКодирования = "A" Тогда
			Биты = Биты + ЛевоA.Получить(Цифра);
		Иначе
			Биты = Биты + ЛевоB.Получить(Цифра);
		КонецЕсли;
	КонецЦикла;

	Биты = Биты + "01010";

	Для Индекс = 8 По 13 Цикл
		Цифра = Сред(КодEAN13, Индекс, 1);
		Биты = Биты + ПравоC.Получить(Цифра);
	КонецЦикла;

	Биты = Биты + "101";

	Возврат Биты;

КонецФункции


&НаСервереБезКонтекста
Функция СформироватьSVGШтрихкодаEAN13(Биты, КодEAN13) Экспорт

	ШиринаМодуля = 2;
	ВысотаОбычнойПолосы = 90;
	ВысотаЗащитнойПолосы = 105;
	ОтступСлева = 30;
	ОтступСверху = 10;
	ШиринаВсего = 260;
	ВысотаВсего = 150;

	SVG = "";
	SVG = SVG + "<svg xmlns='http://www.w3.org/2000/svg' width='" + Строка(ШиринаВсего) + "' height='" + Строка(ВысотаВсего) + "' viewBox='0 0 " + Строка(ШиринаВсего) + " " + Строка(ВысотаВсего) + "'>";
	SVG = SVG + "<rect x='0' y='0' width='" + Строка(ШиринаВсего) + "' height='" + Строка(ВысотаВсего) + "' fill='white'/>";

	X = ОтступСлева;

	Для Индекс = 1 По СтрДлина(Биты) Цикл

		Бит = Сред(Биты, Индекс, 1);
		ЭтоЗащитнаяПолоса = Ложь;

		Если Индекс <= 3 Тогда
			ЭтоЗащитнаяПолоса = Истина;
		КонецЕсли;

		Если Индекс >= 46 И Индекс <= 50 Тогда
			ЭтоЗащитнаяПолоса = Истина;
		КонецЕсли;

		Если Индекс >= 93 Тогда
			ЭтоЗащитнаяПолоса = Истина;
		КонецЕсли;

		Если Бит = "1" Тогда
			Если ЭтоЗащитнаяПолоса Тогда
				ВысотаПолосы = ВысотаЗащитнойПолосы;
			Иначе
				ВысотаПолосы = ВысотаОбычнойПолосы;
			КонецЕсли;

			SVG = SVG + "<rect x='" + Строка(X) + "' y='" + Строка(ОтступСверху) + "' width='" + Строка(ШиринаМодуля) + "' height='" + Строка(ВысотаПолосы) + "' fill='black'/>";
		КонецЕсли;

		X = X + ШиринаМодуля;

	КонецЦикла;

	SVG = SVG + "<text x='6' y='132' font-family='Arial' font-size='22'>"
		+ Сред(КодEAN13, 1, 1)
		+ "</text>";

	SVG = SVG + "<text x='44' y='132' font-family='Arial' font-size='22' letter-spacing='6'>"
		+ Сред(КодEAN13, 2, 6)
		+ "</text>";

	SVG = SVG + "<text x='150' y='132' font-family='Arial' font-size='22' letter-spacing='6'>"
		+ Сред(КодEAN13, 8, 6)
		+ "</text>";

	SVG = SVG + "</svg>";

	Возврат SVG;

КонецФункции


&НаСервереБезКонтекста
Функция РассчитатьКонтрольнуюЦифруEAN13(Код12) Экспорт

	Сумма = 0;

	Для Индекс = 1 По 12 Цикл
		Цифра = Число(Сред(Код12, Индекс, 1));

		Если Индекс % 2 = 0 Тогда
			Сумма = Сумма + Цифра * 3;
		Иначе
			Сумма = Сумма + Цифра;
		КонецЕсли;
	КонецЦикла;

	Остаток = Сумма % 10;

	Если Остаток = 0 Тогда
		Возврат 0;
	Иначе
		Возврат 10 - Остаток;
	КонецЕсли;

КонецФункции


&НаСервереБезКонтекста
Функция ОставитьТолькоЦифры(Текст) Экспорт

	ИсходныйТекст = СтрокаБезопасно(Текст);
	Результат = "";

	Для Индекс = 1 По СтрДлина(ИсходныйТекст) Цикл
		Символ = Сред(ИсходныйТекст, Индекс, 1);
		Если Символ >= "0" И Символ <= "9" Тогда
			Результат = Результат + Символ;
		КонецЕсли;
	КонецЦикла;

	Возврат Результат;

КонецФункции


&НаСервереБезКонтекста
Функция ЭкранироватьHTML(Текст) Экспорт

	Результат = СтрокаБезопасно(Текст);
	Результат = СтрЗаменить(Результат, "&", "&amp;");
	Результат = СтрЗаменить(Результат, "<", "&lt;");
	Результат = СтрЗаменить(Результат, ">", "&gt;");
	Результат = СтрЗаменить(Результат, """", "&quot;");
	Возврат Результат;

КонецФункции


&НаСервереБезКонтекста
Функция ЭкранироватьJS(Текст) Экспорт

	Результат = СтрокаБезопасно(Текст);
	Результат = СтрЗаменить(Результат, "\", "\\");
	Результат = СтрЗаменить(Результат, Символы.ПС, "\n");
	Результат = СтрЗаменить(Результат, Символы.ВК, "");
	Результат = СтрЗаменить(Результат, "'", "\'");
	Результат = СтрЗаменить(Результат, """", "\""");
	Возврат Результат;

КонецФункции


&НаСервереБезКонтекста
Функция СтрокаБезопасно(Значение) Экспорт

	Если Значение = Неопределено Тогда
		Возврат "";
	КонецЕсли;

	Попытка
		Возврат СокрЛП(Строка(Значение));
	Исключение
		Возврат "";
	КонецПопытки;

КонецФункции