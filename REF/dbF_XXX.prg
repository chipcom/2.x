#include 'inkey.ch'
#include 'function.ch'
#include 'common.ch'
#include 'edit_spr.ch'
#include 'chip_mo.ch'

#include 'tbox.ch'

#require 'hbsqlit3'

// =========== F005 ===================
//
// 27.02.21 вернуть массив Классификатор статусов оплаты медицинской помощи F005.xml
Function getf005()

  // F005.xml - Классификатор статусов оплаты медицинской помощи
  // 1 - STNAME(C)  2 - IDIDST(N)  3 - DATEBEG(D)  4 - DATEEND(D)
  Static _arr := {}

  If Len( _arr ) == 0
    AAdd( _arr, { 'Не принято решение об оплате', 0, SToD( '20110101' ), SToD( '' ) } )
    AAdd( _arr, { 'Оплачена', 1, SToD( '20110101' ), SToD( '' ) } )
    AAdd( _arr, { 'Не оплачена', 2, SToD( '20110101' ), SToD( '' ) } )
    AAdd( _arr, { 'Частично оплачена', 3, SToD( '20110101' ), SToD( '' ) } )
  Endif

  Return _arr

// =========== F006 ===================
//
// 19.12.22 вернуть массив Классификатор видов контроля F006.xml
Function getf006()

  // F006.xml - Классификатор видов контроля
  // IDVID,     "N",   2, 0  // Код вида контроля
  // VIDNAME,   "C", 350, 0  // Наименование вида контроля
  // DATEBEG,   "D",   8, 0  // Дата начала действия записи
  // DATEEND,   "D",   8, 0  // Дата окончания действия записи

  Static _arr := {}
  Local db
  Local aTable
  Local nI

  If Len( _arr ) == 0
    Set( _SET_DATEFORMAT, 'yyyy-mm-dd' )
    db := opensql_db()
    aTable := sqlite3_get_table( db, 'SELECT idvid, vidname, datebeg, dateend FROM f006' )
    If Len( aTable ) > 1
      For nI := 2 To Len( aTable )
        AAdd( _arr, { AllTrim( aTable[ nI, 2 ] ), Val( aTable[ nI, 1 ] ), CToD( aTable[ nI, 3 ] ), CToD( aTable[ nI, 4 ] ) } )
      Next
    Endif
    db := nil
    Set( _SET_DATEFORMAT, 'dd.mm.yyyy' )
  Endif

  Return _arr

// =========== F007 ===================
//
// 27.02.21 вернуть массив Классификатор ведомственной принадлежности медицинской организации F007.xml
Function getf007()

  // F007.xml - Классификатор ведомственной принадлежности медицинской организации
  // 1 - VEDNAME(C)  2 - IDVED(N)  3 - DATEBEG(D)  4 - DATEEND(D)
  Static _arr := {}

  If Len( _arr ) == 0
    AAdd( _arr, { 'Муниципального образования', 1, SToD( '20110101' ), SToD( '' ) } )
    AAdd( _arr, { 'Субъекта Российской Федерации', 2, SToD( '20110101' ), SToD( '' ) } )
    AAdd( _arr, { 'Минздравсоцразвития России', 3, SToD( '20110101' ), SToD( '' ) } )
    AAdd( _arr, { 'Минобрнауки России', 4, SToD( '20110101' ), SToD( '' ) } )
    AAdd( _arr, { 'Минобороны России', 5, SToD( '20110101' ), SToD( '' ) } )
    AAdd( _arr, { 'МВД России', 6, SToD( '20110101' ), SToD( '' ) } )
    AAdd( _arr, { 'Минюста России ГУИН', 7, SToD( '20110101' ), SToD( '' ) } )
    AAdd( _arr, { 'ФСБ России', 8, SToD( '20110101' ), SToD( '' ) } )
    AAdd( _arr, { 'РАМН', 9, SToD( '20110101' ), SToD( '' ) } )
    AAdd( _arr, { 'ФМБА России', 10, SToD( '20110101' ), SToD( '' ) } )
    AAdd( _arr, { 'Прочих федеральных министерств и ведомств', 11, SToD( '20110101' ), SToD( '' ) } )
    AAdd( _arr, { 'НУЗ ОАО "РЖД"', 12, SToD( '20110101' ), SToD( '' ) } )
    AAdd( _arr, { 'Автономные МО', 13, SToD( '20110101' ), SToD( '' ) } )
    AAdd( _arr, { 'Общественных, религиозных организаций', 14, SToD( '20110101' ), SToD( '' ) } )
    AAdd( _arr, { 'Иные', 15, SToD( '20110101' ), SToD( '' ) } )
  Endif

  Return _arr

// =========== F008 ===================
//
// 27.02.21 вернуть Классификатор типов документов, подтверждающих факт страхования по ОМС F008.xml
Function getf008()

  // F008.xml - Классификатор типов документов, подтверждающих факт страхования по ОМС
  // 1 - DOCNAME(C)  2 - IDDOC(N)  3 - DATEBEG(D)  4 - DATEEND(D)
  Static _arr := {}

  If Len( _arr ) == 0
    AAdd( _arr, { 'Полис ОМС старого образца', 1, SToD( '20110101' ), SToD( '' ) } )
    AAdd( _arr, { 'Временное свидетельство, подтверждающее оформление полиса обязательного медицинского страхования', 2, SToD( '20110101' ), SToD( '' ) } )
    AAdd( _arr, { 'Полис ОМС единого образца', 3, SToD( '20110101' ), SToD( '' ) } )
  Endif

  Return _arr

// =========== F009 ===================
//
// 27.02.21 вернуть Классификатор статуса застрахованного лица F009.xml
Function getf009()

  // F009.xml - Классификатор статуса застрахованного лица
  // 1 - StatusName(C)  2 - IDStatus(N)  3 - DATEBEG(D)  4 - DATEEND(D)
  Static _arr := {}

  If Len( _arr ) == 0
    AAdd( _arr, { 'Работающий', 1, SToD( '20110101' ), SToD( '' ) } )
    AAdd( _arr, { 'Неработающий', 2, SToD( '20110101' ), SToD( '' ) } )
  Endif

  Return _arr

// =========== F010 ===================
//
// 06.06.26 вернуть массив регионов по справочнику регионов ТФОМС F010.xml
Function getf010()

  // F010.xml - Классификатор субъектов Российской Федерации
  // KOD_TF,       "C",      2,      0  // Код ТФОМС
  // KOD_OKATO,     "C",    5,      0  // Код по ОКАТО (Приложение А O002).
  // SUBNAME,     "C",    254,      0  // Наименование субъекта РФ
  // OKRUG,     "N",        1,      0  // Код федерального округа
  // DATEBEG,   "D",   8, 0  // Дата начала действия записи
  // DATEEND,   "D",   8, 0   // Дата окончания действия записи

  Static _arr := {}
  Local db
  Local aTable
  Local nI

  If Len( _arr ) == 0
    Set( _SET_DATEFORMAT, 'yyyy-mm-dd' )
    db := opensql_db()
    aTable := sqlite3_get_table( db, 'SELECT subname, kod_tf, okrug, kod_okato, datebeg, dateend FROM f010' )
    If Len( aTable ) > 1
      For nI := 2 To Len( aTable )
        AAdd( _arr, { AllTrim( aTable[ nI, 1 ] ), AllTrim( aTable[ nI, 2 ] ), Val( aTable[ nI, 3 ] ), AllTrim( aTable[ nI, 4 ] ), CToD( aTable[ nI, 5 ] ), CToD( aTable[ nI, 6 ] ) } )
      Next
    Endif
    db := nil
//    AAdd( _arr, { 'Федерального подчинения', '99', 0 } )
    Set( _SET_DATEFORMAT, 'dd.mm.yyyy' )
  Endif

  Return _arr

// =========== F011 ===================
//
// 19.12.22 вернуть Классификатор типов документов, удостоверяющих личность F011.xml
Function getf011()

  // F011.xml - Классификатор типов документов, удостоверяющих личность
  // IDDoc,     "C",   2, 0  // Код типа документа
  // DocName,   "C", 254, 0  // Наименование типа документа
  // DocSer,    "C",  10, 0  // Маска серии документа
  // DocNum,    "C",  20, 0  // Маска номера документа
  // DATEBEG,   "D",   8, 0  // Дата начала действия записи
  // DATEEND,   "D",   8, 0  // Дата окончания действия записи

  Static _arr := {}
  Local db
  Local aTable
  Local nI

  If Len( _arr ) == 0
    Set( _SET_DATEFORMAT, 'yyyy-mm-dd' )
    db := opensql_db()
    aTable := sqlite3_get_table( db, 'SELECT docname, iddoc, datebeg, dateend, docser, docnum FROM f011' )
    If Len( aTable ) > 1
      For nI := 2 To Len( aTable )
        AAdd( _arr, { AllTrim( aTable[ nI, 1 ] ), Val( aTable[ nI, 2 ] ), CToD( aTable[ nI, 3 ] ), CToD( aTable[ nI, 4 ] ), AllTrim( aTable[ nI, 5 ] ), AllTrim( aTable[ nI, 6 ] ) } )
      Next
    Endif
    db := nil
    Set( _SET_DATEFORMAT, 'dd.mm.yyyy' )
  Endif

  Return _arr

// =========== F012 ===================
//
// 27.02.21 вернуть Справочник ошибок форматно-логического контроля F012.xml
Function getf012()

  // F012.xml - Справочник ошибок форматно-логического контроля
  // 1 - Opis(C)  2 - Kod(N)  3 - DATEBEG(D)  4 - DATEEND(D)  5 - DopInfo(C)
  Static _arr := {}

  If Len( _arr ) == 0
    AAdd( _arr, { "Ошибочный порядок тегов", 901, SToD( "20110101" ), SToD( "" ), "Нарушен порядок следования тегов, либо отсутствует обязательный тег." } )
    AAdd( _arr, { "Отсутствует обязательное поле", 902, SToD( "20110101" ), SToD( "" ), "Отсутствует значение в обязательном теге." } )
    AAdd( _arr, { "Неверный тип данных", 903, SToD( "20110101" ), SToD( "" ), "Заполненное поле содержит данные, не соответствующие его типу." } )
    AAdd( _arr, { "Неверный код", 904, SToD( "20110101" ), SToD( "" ), "Значение не соответствует допустимому." } )
    AAdd( _arr, { "Дубль ключевого идентификатора", 905, SToD( "20110101" ), SToD( "" ), "Уникальный код уже использовался в данном файле." } )
    AAdd( _arr, { "Неверный формат пакета", 801, SToD( "20110101" ), SToD( "" ), "Пакет не упакован в архив формата zip." } )
    AAdd( _arr, { "Неверное имя пакета", 802, SToD( "20110101" ), SToD( "" ), "Имя пакета не соответствует документации" } )
    AAdd( _arr, { "В пакете содержатся не все файлы", 803, SToD( "20110101" ), SToD( "" ), "Один или два файлы не найдены в zip архиве" } )
    AAdd( _arr, { "Неверное значение элемента", 804, SToD( "20110101" ), SToD( "" ), "Неверное значение элемента" } )
    AAdd( _arr, { "Пакет с таким именем был зарегистрирован ранее", 805, SToD( "20110101" ), SToD( "" ), "Пакет с таким именем был зарегистрирован ранее" } )
  Endif

  Return _arr

// =========== F014 ===================
//
// 19.05.23 вернуть массив справочнику ФФОМС F014.xml
Function getf014()

  // F014.xml - Классификатор причин отказа в оплате медицинской помощи
  // Kod,     "N",   3, 0  // Код ошибки
  // IDVID,   "N",   1, 0  // Код вида контроля, резервное поле
  // Naim,    "C",1000, 0  // Наименование причины отказа
  // Osn,     "C",  20, 0  // Основание отказа
  // Komment, "C", 100, 0  // Служебный комментарий
  // KodPG,   "C",  20, 0  // Код по форме N ПГ
  // DATEBEG, "D",   8, 0  // Дата начала действия записи
  // DATEEND, "D",   8, 0   // Дата окончания действия записи

  // возвращает массив
  Static _arr
  Static time_load
  Local db
  Local aTable
  Local nI

  If timeout_load( @time_load )
    _arr := {}
    Set( _SET_DATEFORMAT, 'yyyy-mm-dd' )
    db := opensql_db()
    aTable := sqlite3_get_table( db, 'SELECT ' + ;
      'kod, ' + ;
      'osn, ' + ;
      'naim, ' + ;
      'komment, ' + ;
      'datebeg, ' + ;
      'dateend ' + ;
      'FROM f014' )
    If Len( aTable ) > 1
      For nI := 2 To Len( aTable )
        AAdd( _arr, { Val( aTable[ nI, 1 ] ), ;
          AllTrim( aTable[ nI, 1 ] ) + ' (' + AllTrim( aTable[ nI, 2 ] ) + ') ' + AllTrim( aTable[ nI, 3 ] ), ;
          AllTrim( aTable[ nI, 4 ] ), ;
          AllTrim( aTable[ nI, 2 ] ) } )
      Next
    Endif
    db := nil
    Set( _SET_DATEFORMAT, 'dd.mm.yyyy' )
  Endif

  Return _arr

// 08.04.25 вернуть строку для кода дефекта с описанием ошибки ФФОМС из справочника F014
Function ret_f014( lkod )

  Local arrErrors := getf014()
  Local row := {}

  For Each row in arrErrors
    If row[ 1 ] == lkod
      Return '(' + lstr( row[ 1 ] ) + ') ' + row[ 2 ] + ', [' + row[ 3 ] + ']'
    Endif
  Next

  Return 'Неизвестная категория проверки с идентификатором: ' + Str( lkod )

// 31.01.25 вернуть строку для кода дефекта с описанием ошибки ФФОМС из справочника F014
Function retarr_f014( lkod, isEmpty )

  Local arrErrors := getf014()
  Local row := {}

  For Each row in arrErrors
    If row[ 1 ] == lkod
      Return row
    Endif
  Next

Return iif( isEmpty, {}, { 'Неизвестная категория проверки с идентификатором: ' + Str( lkod ), '', '' } )

// =========== F015 ===================
//
// 17.02.21 вернуть массив справочнику ТФОМС F015.xml
Function getf015()

  // F015.xml - Классификатор федеральных округов
  // 1 - OKRNAME(C)  2 - KOD_OK(N)  3 - DATEBEG(D)  4 - DATEEND(D)
  Local dbName := "f015"
  Static _arr := {}

  If Len( _arr ) == 0
    AAdd( _arr, { "Центральный федеральный округ", 1, SToD( "20110101" ), SToD( "" ) } )
    AAdd( _arr, { "Южный федеральный округ", 2, SToD( "20110101" ), SToD( "" ) } )
    AAdd( _arr, { "Северо-Западный федеральный округ", 3, SToD( "20110101" ), SToD( "" ) } )
    AAdd( _arr, { "Дальневосточный федеральный округ", 4, SToD( "20110101" ), SToD( "" ) } )
    AAdd( _arr, { "Сибирский федеральный округ", 5, SToD( "20110101" ), SToD( "" ) } )
    AAdd( _arr, { "Уральский федеральный округ", 6, SToD( "20110101" ), SToD( "" ) } )
    AAdd( _arr, { "Приволжский федеральный округ", 7, SToD( "20110101" ), SToD( "" ) } )
    AAdd( _arr, { "Северо-Кавказский федеральный округ", 8, SToD( "20110101" ), SToD( "" ) } )
    AAdd( _arr, { "-", 0, SToD( "20110101" ), SToD( "" ) } )
  Endif

  Return _arr
