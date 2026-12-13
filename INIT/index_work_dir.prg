#include 'function.ch'
#include 'chip_mo.ch'

#define NUMBER_YEAR 3 // число лет для переиндексации назад
#define INDEX_NEED  2 // число лет обязательной переиндексации

// 04.06.26 проверка наличия справочников НСИ
Function files_nsi_exists( dir_file )

  Local lRet := .t.
  Local i
  Local sbase
  Local aError := {}
  Local cDbf := '.dbf'
  Local cDbt := '.dbt'
  Local arr_f  := { '_okator', '_okatoo', '_okatos', '_okatoo8', '_okatos8' }
  Local arr_check := {}
  Local prefix
  Local arr_TFOMS
  Local nSize

  sbase := dir_file + FILE_NAME_SQL
  If ! hb_FileExists( sbase )
    AAdd( aError, 'Отсутствует файл: ' + sbase )
  Else
    If ( nSize := hb_vfSize( sbase ) ) < 3362000
      AAdd( aError, 'Размер файла "' + sbase + '" меньше 3362000 байт. Обратитесь к разработчикам.' )
    Endif
  Endif

  fill_exists_files_tfoms( dir_file )

  // справочники диагнозов
  sbase := dir_file + '_mo_mkb' + cDbf
  AAdd( arr_check, sbase )
  sbase := dir_file + '_mo_mkbg' + cDbf
  AAdd( arr_check, sbase )
  sbase := dir_file + '_mo_mkbk' + cDbf
  AAdd( arr_check, sbase )

  // услуги <-> специальности
  sbase := dir_file + '_mo_spec' + cDbf
  AAdd( arr_check, sbase )

  // услуги <-> профили
  sbase := dir_file + '_mo_prof' + cDbf
  AAdd( arr_check, sbase )

  // onkko_vmp
  sbase := dir_file + '_mo_ovmp' + cDbf
  AAdd( arr_check, sbase )

  // справочник подразделений из паспорта ЛПУ
  sbase := dir_file + '_mo_podr' + cDbf
  AAdd( arr_check, sbase )

  // справочник соответствия профиля мед.помощи с профилем койки
  sbase := dir_file + '_mo_prprk' + cDbf
  AAdd( arr_check, sbase )

  // ОКАТО
  For i := 1 To Len( arr_f )
    sbase := dir_file + arr_f[ i ] + cDbf
    AAdd( arr_check, sbase )
  Next

  // проверим существование файлов
  For i := 1 To Len( arr_check )
    If ! hb_FileExists( arr_check[ i ] )
      AAdd( aError, 'Отсутствует файл: ' + arr_check[ i ] )
    Endif
  Next

  prefix := dir_file + prefixfilerefname( WORK_YEAR )
  arr_TFOMS := array_exists_files_tfoms( WORK_YEAR )
  For i := 1 To Len( arr_TFOMS )
    If ! arr_TFOMS[ i, 2 ]
      AAdd( aError, 'Отсутствует файл: ' + prefix + arr_TFOMS[ i, 1 ] + cDbf )
    Endif
  Next

  If Len( aError ) > 0
    AAdd( aError, 'Работа невозможна!' )
    f_message( aError, , 'GR+/R', 'W+/R', 13 )
    Inkey( 0 )
    lret := .f.
  Endif
  Return lRet

// 13.12.26 проверка и переиндексирование справочников ТФОМС
Function index_work_dir( dir_spavoch, working_dir, flag )

  Local fl := .t., i, buf := save_maxrow()
  Local arrRefFFOMS := {}, row_flag := .t.
  Local lSchema := .f.
  Local countYear
  Local cVar
  Local sbase

  Default flag To .f.

  If flag
    mywait( 'Подождите, идет переиндексация файлов НСИ в рабочей области...' )
  Else
    mywait( 'Подождите, идет проверка служебных данных в рабочем каталоге...' )
  Endif 

  // справочник диагнозов
  sbase := '_mo_mkb'
  r_use( dir_spavoch + sbase )
  Index On FIELD->shifr + Str( FIELD->ks, 1 ) to ( working_dir + sbase )
  dbCloseArea()

  // услуги <-> специальности
  sbase := '_mo_spec'
  r_use( dir_spavoch + sbase )
  Index On FIELD->shifr + Str( FIELD->vzros_reb, 1 ) + Str( FIELD->prvs_new, 6 ) to ( working_dir + sbase )
  ( sbase )->( dbCloseArea() )

  // услуги <-> профили
  sbase := '_mo_prof'
  r_use( dir_spavoch + sbase )
  Index On FIELD->shifr + Str( FIELD->vzros_reb, 1 ) + Str( FIELD->profil, 3 ) to ( working_dir + sbase )
  ( sbase )->( dbCloseArea() )

  If flag
    For countYear = BEGIN_YEAR To WORK_YEAR
      fl := dep_index_and_fill( countYear, dir_spavoch, working_dir, flag )  // справочник отделений на countYear год
      fl := usl_index( countYear, dir_spavoch, working_dir, flag )    // справочник услуг ТФОМС на countYear год
      fl := uslc_index( countYear, dir_spavoch, working_dir, flag )   // цены на услуги на countYear год
      fl := uslf_index( countYear, dir_spavoch, working_dir, flag )   // справочник услуг ФФОМС countYear
      fl := unit_index( countYear, dir_spavoch, working_dir, flag )   // план-заказ
      fl := k006_index( countYear, dir_spavoch, working_dir, flag )
    Next
  Else
    fl := dep_index_and_fill( WORK_YEAR, dir_spavoch, working_dir, flag )  // справочник отделений на countYear год
    fl := usl_index( WORK_YEAR, dir_spavoch, working_dir, flag )    // справочник услуг ТФОМС на countYear год
    fl := uslc_index( WORK_YEAR, dir_spavoch, working_dir, flag )   // цены на услуги на countYear год
    fl := uslf_index( WORK_YEAR, dir_spavoch, working_dir, flag )   // справочник услуг ФФОМС countYear
    fl := unit_index( WORK_YEAR, dir_spavoch, working_dir, flag )   // план-заказ
    fl := k006_index( WORK_YEAR, dir_spavoch, working_dir, flag )
  Endif

  load_exists_uslugi()

  For i := BEGIN_YEAR To WORK_YEAR
    cVar := 'is_' + SubStr( Str( i, 4 ), 3 ) + '_VMP'
    memvar->is_MO_VMP := memvar->is_MO_VMP .or. __mvGet( cVar )
  Next

  // onkko_vmp
  sbase := '_mo_ovmp'
  r_use( dir_spavoch + sbase )
  Index On Str( FIELD->metod, 3 ) to ( working_dir + sbase )
  ( sbase )->( dbCloseArea() )

  // справочник подразделений из паспорта ЛПУ
  sbase := '_mo_podr'
  r_use( dir_spavoch + sbase )
  Index On FIELD->codemo + PadR( Upper( FIELD->kodotd ), 25 ) to ( working_dir + sbase )
  ( sbase )->( dbCloseArea() )

  // справочник соответствия профиля мед.помощи с профилем койки
  sbase := '_mo_prprk'
  r_use( dir_spavoch + sbase )
  Index On Str( FIELD->profil, 3 ) + Str( FIELD->profil_k, 3 ) to ( working_dir + sbase )
  ( sbase )->( dbCloseArea() )

  // справочник ОКАТО
  okato_index( flag )
  //
  rest_box( buf )
  Return Nil

// 13.12.26
Function dep_index_and_fill( val_year, dir_spavoch, working_dir, flag )

  Local sbase

  Default flag To .f.
  sbase := prefixfilerefname( val_year ) + 'dep'  // справочник отделений на конкретный год
  If hb_vfExists( dir_spavoch + sbase + sdbf() )
    r_use( dir_spavoch + sbase, , 'DEP' )
    Index On Str( FIELD->code, 3 ) to ( working_dir + sbase ) For FIELD->codem == glob_mo()[ _MO_KOD_TFOMS ]

    If val_year == WORK_YEAR
      dbEval( {|| AAdd( memvar->mm_otd_dep, { AllTrim( dep->name_short ) + ' (' + AllTrim( dep->name ) + ')', dep->code, dep->place } ) } )
      If ( memvar->is_otd_dep := ( Len( memvar->mm_otd_dep ) > 0 ) )
        ASort( memvar->mm_otd_dep, , , {| x, y| x[ 1 ] < y[ 1 ] } )
      Endif
    Endif
    Use
    If memvar->is_otd_dep
      sbase := prefixfilerefname( val_year ) + 'deppr' // справочник отделения + профили  на конкретный год
      If hb_vfExists( dir_spavoch + sbase + sdbf() )
        r_use( dir_spavoch + sbase, , 'DEP' )
        Index On Str( FIELD->code, 3 ) + Str( FIELD->pr_mp, 3 ) to ( working_dir + sbase ) For FIELD->codem == glob_mo()[ _MO_KOD_TFOMS ]
        dep->( dbCloseArea() )
      Endif
    Endif
  Endif
  Return Nil

// 13.12.26
Function usl_index( val_year, dir_spavoch, working_dir, flag )

  Local sbase
  Local shifrVMP

  Default flag To .f.
  sbase := prefixfilerefname( val_year ) + 'usl'  // справочник услуг ТФОМС на конкретный год
  If hb_vfExists( dir_spavoch + sbase + sdbf() )
    r_use( dir_spavoch + sbase, , 'LUSL' )
    Index On FIELD->shifr to ( working_dir + sbase )
    If val_year == WORK_YEAR
      shifrVMP := code_services_vmp( WORK_YEAR )
      lusl->( dbSeek( shifrVMP ) )    //  find ( shifrVMP )
      Do While Left( lusl->shifr, 5 ) == shifrVMP .and. !Eof()
        arr_VMP( Int( Val( SubStr( lusl->shifr, 6 ) ) ) )
        lusl->( dbSkip() )      //  Skip
      Enddo
    Endif
    dbCloseAll()
  Endif
  Return Nil

// 23.03.23
Function uslc_index( val_year, dir_spavoch, working_dir, flag )

  Local sbase, prefix
  Local index_usl_name

  Default flag To .f.
  prefix := prefixfilerefname( val_year )
  sbase :=  prefix + 'uslc'  // цены на услуги на конкретный год
  If hb_vfExists( dir_spavoch + sbase + sdbf() )
    index_usl_name :=  prefix + 'uslu'  //

    r_use( dir_spavoch + sbase, , 'LUSLC' )
    Index On FIELD->shifr + Str( FIELD->vzros_reb, 1 ) + Str( FIELD->depart, 3 ) + DToS( FIELD->datebeg ) to ( working_dir + sbase ) ;
      For FIELD->codemo == glob_mo()[ _MO_KOD_TFOMS ]
    Index On FIELD->codemo + FIELD->shifr + Str( FIELD->vzros_reb, 1 ) + Str( FIELD->depart, 3 ) + DToS( FIELD->datebeg ) to ( working_dir + index_usl_name ) ;
      For FIELD->codemo == glob_mo()[ _MO_KOD_TFOMS ] // для совместимости со старой версией справочника

    dbCloseAll()
  Endif
  Return Nil

// 13.12.26
Function uslf_index( val_year, dir_spavoch, working_dir, flag )

  Local sbase

  Default flag To .f.
  sbase := prefixfilerefname( val_year ) + 'uslf'  // справочник услуг ФФОМС на конкретный год
  If hb_vfExists( dir_spavoch + sbase + sdbf() )
    r_use( dir_spavoch + sbase, , 'LUSLF' )
    Index On FIELD->shifr to ( working_dir + sbase )
    luslf->( dbCloseArea() )
  Endif
  Return Nil

// 13.12.26
Function unit_index( val_year, dir_spavoch, working_dir, flag )

  Local sbase

  Default flag To .f.
  sbase := prefixfilerefname( val_year ) + 'unit'  // план-заказ на конкретный год
  If hb_vfExists( dir_spavoch + sbase + sdbf() )
    r_use( dir_spavoch + sbase )
    Index On Str( FIELD->code, 3 ) to ( working_dir + sbase )
    ( sbase )->( dbCloseArea() )
  Endif
  Return Nil

// 13.12.26
Function k006_index( val_year, dir_spavoch, working_dir, flag )

  Local sbase

  Default flag To .f.

  sbase := prefixfilerefname( val_year ) + 'k006'  //
  If hb_vfExists( dir_spavoch + sbase + sdbf() ) .and. hb_vfExists( dir_spavoch + sbase + sdbt() )
    r_use( dir_spavoch + sbase )
    Index On SubStr( FIELD->shifr, 1, 2 ) + FIELD->ds + FIELD->sy + FIELD->age + FIELD->sex + FIELD->los to ( working_dir + sbase ) // по диагнозу/операции
    Index On SubStr( FIELD->shifr, 1, 2 ) + FIELD->sy + FIELD->ds + FIELD->age + FIELD->sex + FIELD->los to ( working_dir + sbase + '_' ) // по операции/диагнозу
    Index On FIELD->ad_cr to ( working_dir + sbase + 'AD' ) // по дополнительному критерию Байкин
    // index on FIELD->ad_cr1 to (working_dir + sbase + 'AD1') // по диапазону фракций, на будующее
    ( sbase )->( dbCloseArea() )
  Endif
  Return Nil
