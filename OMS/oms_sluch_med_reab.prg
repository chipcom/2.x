#include 'inkey.ch'
#include 'function.ch'
#include 'edit_spr.ch'
#include 'chip_mo.ch'
#include 'chip_color.ch'

// 13.12.26 амбулаторная медицинская реабилитация - добавление или редактирование случая (листа учета)
Function oms_sluch_med_reab( Loc_kod, kod_kartotek )

  // Loc_kod - код по БД human.dbf (если =0 - добавление листа учета)
  // kod_kartotek - код по БД kartotek.dbf (если =0 - добавление в картотеку)

  Static skod_diag := '     ', st_n_data, st_k_data, ;
    st_vrach := 0, st_rslt := 0, st_ishod := 0
  static st_MOP := 1

  Local str_1
  Local j // счетчик строк экрана
  Local bg := {| o, k| get_mkb10( o, k, .t. ) }, ;
    buf, tmp_color := SetColor(), a_smert := {}, ;
    p_uch_doc := '@!', pic_diag := '@K@!', ;
    pos_read := 0, k_read := 0, count_edit := 0, ;
    fl_write_sluch := .f., when_uch_doc := .t.
  Local tlist_rslt, list_rslt := {}, list_ishod, row
  Local aReab, sArr := ''

  Default st_n_data To sys_date, st_k_data To sys_date
  Default Loc_kod To 0, kod_kartotek To 0

  //
  buf := SaveScreen()

  Private tmp_M003 := create_classif_ffoms( 2, 'M003' ) // M003
  Private tmp_V040 := create_classif_ffoms( 2, 'V040' ) // MOP

  Private mm_rslt, mm_ishod, rslt_umolch := 0, ishod_umolch := 0, ;
    m1USL_OK := USL_OK_POLYCLINIC, mUSL_OK, ;    // только амбулаторно
    m1PROFIL := 158, mPROFIL     // медицинская реабилитация

  Private mkod := Loc_kod, ;
    mkod_k := kod_kartotek, fl_kartotek := ( kod_kartotek == 0 ), ;
    mtip_h, ;
    m1lpu := glob_uch[ 1 ], mlpu, ;
    m1otd := glob_otd[ 1 ], motd, ;
    mfio := Space( 50 ), mpol, mdate_r, madres, mmr_dol, ;
    m1fio_kart := 1, mfio_kart, ;
    m1vzros_reb, mvzros_reb, mpolis, m1rab_nerab, M1VZ := 1, ;
    much_doc    := Space( 10 ),; // вид и номер учетного документа
    m1npr_mo := '', mnpr_mo := Space( 20 ), mnpr_date := CToD( '' ), mNAPR_NUM := Space( 20 ), ;
    mkod_diag   := skod_diag, ; // шифр 1-ой осн.болезни
    mrslt, m1rslt := st_rslt, ; // результат
    mishod, m1ishod := st_ishod, ; // исход
    m1company := 0, mcompany, mm_company, ;
    mkomu, m1komu := 0, m1str_crb := 0, ; // 0-ОМС,1-компании,3-комитеты/ЛПУ,5-личный счет
    m1reg_lech := 0, mreg_lech, ;
    mn_data     := st_n_data, ; // дата начала лечения
    mk_data     := st_k_data, ; // дата окончания лечения
    MCENA_1     := 0, ; // стоимость лечения
    MVRACH      := Space( 10 ), ; // фамилия и инициалы лечащего врача
    M1VRACH := st_vrach, MTAB_NOM := 0, m1prvs := 0, ; // код, таб.№ и спец-ть лечащего врача
    msmo := '', rec_inogSMO := 0, ;
    mokato, m1okato := '', mismo, m1ismo := '', mnameismo := Space( 100 ), ;
    mvidpolis, m1vidpolis := 1, mspolis := Space( 10 ), mnpolis := Space( 20 ), ;
    mvidreab, m1vidreab := 0, ;           // реабилитация по заболеваниям
    mshrm, m1shrm := 0, ;                 // Шкала Реабилитационной Маршрутизации
    mvto, m1vto := 0                      // Использование высокотехнологического оборудования

  private ;                   // для совместимости
    MKOD_DIAG0  := Space( 6 ), ; // шифр первичного диагноза
    MKOD_DIAG2  := Space( 5 ), ; // шифр 2-ой осн.болезни
    MKOD_DIAG3  := Space( 5 ), ; // шифр 3-ой осн.болезни
    MKOD_DIAG4  := Space( 5 ), ; // шифр 4-ой осн.болезни
    MSOPUT_B1   := Space( 5 ), ; // шифр 1-ой сопутствующей болезни
    MSOPUT_B2   := Space( 5 ), ; // шифр 2-ой сопутствующей болезни
    MSOPUT_B3   := Space( 5 ), ; // шифр 3-ой сопутствующей болезни
    MSOPUT_B4   := Space( 5 ), ; // шифр 4-ой сопутствующей болезни
    MDIAG_PLUS  := Space( 8 ), ; // дополнения к диагнозам
    MOSL1       := Space( 6 ), ; // шифр 1-ого диагноза осложнения заболевания
    MOSL2       := Space( 6 ), ; // шифр 2-ого диагноза осложнения заболевания
    MOSL3       := Space( 6 )    // шифр 3-ого диагноза осложнения заболевания

  Private m1MOP := st_MOP, mMOP := Space( 25 )    // место обращения (посещения) tmp_V040
  private m1MO_PR := Space( 6 ), mMO_PR := Space( 20 ) // МО прикрепления
  private m1PROFIL_M := 17, mPROFIL_M     // медицинская реабилитация

  r_use( dir_server() + 'human_2', , 'HUMAN_2' )
  r_use( dir_server() + 'human_', , 'HUMAN_' )
  r_use( dir_server() + 'human', , 'HUMAN' )
  Set Relation To RecNo() into HUMAN_, To RecNo() into HUMAN_2
  If mkod_k > 0
    r_use( dir_server() + 'kartote2', , 'KART2' )
    kart2->( dbGoto( mkod_k ) )   //  Goto ( mkod_k )
    r_use( dir_server() + 'kartote_', , 'KART_' )
    kart_->( dbGoto( mkod_k ) )   //  Goto ( mkod_k )
    r_use( dir_server() + 'kartotek', , 'KART' )
    kart->( dbGoto( mkod_k ) )   //  Goto ( mkod_k )
    M1FIO       := 1
    mfio        := kart->fio
    mpol        := kart->pol
    mdate_r     := kart->date_r
    M1VZROS_REB := kart->VZROS_REB
    mADRES      := kart->ADRES
    mMR_DOL     := kart->MR_DOL
    m1RAB_NERAB := kart->RAB_NERAB
    M1VZ        := kart->VZ
    mPOLIS      := kart->POLIS
    m1VIDPOLIS  := kart_->VPOLIS
    mSPOLIS     := kart_->SPOLIS
    mNPOLIS     := kart_->NPOLIS
    m1okato     := kart_->KVARTAL_D    // ОКАТО субъекта РФ территории страхования
    msmo        := kart_->SMO

    m1MO_PR := code_TFOMS_to_FFOMS( kart2->mo_pr )
    if Empty( m1MO_PR )
      mMO_PR := Space( 20 )
    else
      mMO_PR := Substr( inieditspr( A__MENUVERT, get_f032_prik(), m1MO_PR ), 1, 20 )
    endif

    If kart->MI_GIT == 9
      m1komu    := kart->KOMU
      m1str_crb := kart->STR_CRB
    Endif
    If eq_any( is_uchastok, 1, 3 )
      much_doc := PadR( amb_kartan(), 10 )
    Elseif mem_kodkrt == 2
      much_doc := PadR( lstr( mkod_k ), 10 )
    Endif
    If AllTrim( msmo ) == '34'
      mnameismo := ret_inogsmo_name( 1, , .t. ) // открыть и закрыть
    Endif

    // проверка исхода = СМЕРТЬ
    Select HUMAN
    Set Index to ( dir_server() + 'humankk' )
    arr_patient_died_during_treatment( mkod_k, loc_kod )
    Set Index To
  Endif

  If Loc_kod > 0
    Select HUMAN
    human->( dbGoto( Loc_kod ) )     //  Goto ( Loc_kod )
    M1LPU       := human->LPU
    M1OTD       := human->OTD
    M1FIO       := 1
    mfio        := human->fio
    mpol        := human->pol
    mdate_r     := human->date_r
    MTIP_H      := human->tip_h
    M1VZROS_REB := human->VZROS_REB
    MADRES      := human->ADRES         // адрес больного
    MMR_DOL     := human->MR_DOL        // место работы или причина безработности
    M1RAB_NERAB := human->RAB_NERAB     // 0-работающий, 1-неработающий
    M1VZ        := human->VZ
    much_doc    := human->uch_doc
    m1reg_lech  := human->reg_lech
    m1VRACH     := human_->vrach
    MKOD_DIAG   := human->KOD_DIAG
    MPOLIS      := human->POLIS         // серия и номер страхового полиса

    m1VIDPOLIS  := human_->VPOLIS
    mSPOLIS     := human_->SPOLIS
    mNPOLIS     := human_->NPOLIS
    If Empty( Val( msmo := human_->SMO ) )
      m1komu := human->KOMU
      m1str_crb := human->STR_CRB
    Else
      m1komu := m1str_crb := 0
    Endif

    m1okato    := human_->OKATO  // ОКАТО субъекта РФ территории страхования
    m1USL_OK   := human_->USL_OK
    m1PROFIL   := human_->PROFIL
    m1NPR_MO   := human_->NPR_MO
    mNPR_DATE  := human_2->NPR_DATE
    mNAPR_NUM   := get_NAPR_MO( human->kod, _NPR_LECH ) // получить номер направления на лечение, если есть

    aReab      := list2arr( human_2->PC5 )
    if len( aReab ) > 0
      m1vidreab  := aReab[ 1 ]
      m1shrm     := aReab[ 2 ]
      if len( aReab ) > 2
        m1vto     := aReab[ 3 ]
      endif
    endif
    mn_data    := human->N_DATA
    mk_data    := human->K_DATA
    m1rslt     := human_->RSLT_NEW
    m1ishod    := human_->ISHOD_NEW
    m1MOP      := human->MOP           // место обращения
    m1MO_PR    := human->mo_pr
    m1PROFIL_M := human->PROFIL_M      // Профиль медицинской помощи M003

    mcena_1 := human->CENA_1

    If AllTrim( msmo ) == '34'
      mnameismo := ret_inogsmo_name( 2, @rec_inogSMO, .t. ) // открыть и закрыть
    Endif
  Endif

  If !( Left( msmo, 2 ) == '34' ) // не Волгоградская область
    m1ismo := msmo
    msmo := '34'
  Endif

  If Loc_kod == 0
    r_use( dir_server() + 'mo_otd', , 'OTD' )
    otd->( dbGoto( m1otd ) )     //  Goto ( m1otd )
  Endif
  r_use( dir_server() + 'mo_uch', , 'UCH' )
  uch->( dbGoto( m1lpu ) )     //  Goto ( m1lpu )
  mlpu := RTrim( uch->name )

  If m1vrach > 0
    r_use( dir_server() + 'mo_pers', , 'P2' )
    p2->( dbGoto( m1vrach ) )        //  Goto ( m1vrach )
    MTAB_NOM := p2->tab_nom
    m1prvs := -ret_new_spec( p2->prvs, p2->prvs_new )
    mvrach := PadR( fam_i_o( p2->fio ) + ' ' + ret_str_spec( p2->PRVS_021 ), 36 )
  Endif

  dbCloseAll()

  tlist_rslt := getrslt_usl_date( m1USL_OK, mk_data )
  For Each row in tlist_rslt
    If Between( row[ 2 ], 301, 315 )
      AAdd( list_rslt, row )
    Endif
  Next
  list_ishod := getishod_usl_date( m1USL_OK, mk_data )

  MFIO_KART := _f_fio_kart()
  mvzros_reb := inieditspr( A__MENUVERT, menu_vzros(), m1vzros_reb )
  mUSL_OK   := inieditspr( A__MENUVERT, getv006(), m1USL_OK )

  mPROFIL   := inieditspr( A__MENUVERT, getv002(), m1PROFIL )
  If !Empty( m1NPR_MO )
    mNPR_MO := ret_mo( m1NPR_MO )[ _MO_SHORT_NAME ]
  Endif
  mPROFIL_M := inieditspr( A__MENUVERT, getM003(),  m1PROFIL_M )

  mvto     := inieditspr( A__MENUVERT, arr_NO_YES(), m1vto )

  mvidreab  := inieditspr( A__MENUVERT, type_reabilitacia( m1vto ), m1vidreab )
  mshrm     := inieditspr( A__MENUVERT, type_shrm_reabilitacia( m1vto ), m1shrm )

  mrslt     := inieditspr( A__MENUVERT, list_rslt, m1rslt )
  mishod    := inieditspr( A__MENUVERT, list_ishod, m1ishod )

  mvidpolis := inieditspr( A__MENUVERT, mm_vid_polis(), m1vidpolis )
  motd      := inieditspr( A__POPUPMENU, dir_server() + 'mo_otd', m1otd )
  mokato    := inieditspr( A__MENUVERT, glob_array_srf(), m1okato )
  mkomu     := inieditspr( A__MENUVERT, mm_komu(), m1komu )
  mismo     := init_ismo( m1ismo )
  mMOP      := SubStr( inieditspr( A__MENUVERT, getv040(), m1MOP ), 1, 25 )

  if Empty( m1MO_PR )
    mMO_PR := Space( 20 )
  else
    mMO_PR := Substr( inieditspr( A__MENUVERT, get_f032_prik(), m1MO_PR ), 1, 20 )
  endif

  f_valid_komu(, -1 )
  If m1komu == 0
    m1company := Int( Val( msmo ) )
  Elseif eq_any( m1komu, 1, 3 )
    m1company := m1str_crb
  Endif
  mcompany  := inieditspr( A__MENUVERT, mm_company, m1company )
  If m1company == 34
    If !Empty( mismo )
      mcompany := PadR( mismo, 38 )
    Elseif !Empty( mnameismo )
      mcompany := PadR( mnameismo, 38 )
    Endif
  Endif

  //
  str_1 := ' случая (листа учёта)'
  If Loc_kod == 0
    str_1 := 'Добавление' + str_1
    mtip_h := yes_vypisan
  Else
    str_1 := 'Редактирование' + str_1
  Endif
  pr_1_str( str_1 )
  SetColor( COLOR8 )
  myclear( 1 )

  SetColor( CDATACGET )
  make_diagp( 1 )  // сделать 'шестизначные' диагнозы

  Do While .t.
    pr_1_str( str_1 )
    j := 1
    myclear( j )
    If yes_num_lu == 1 .and. Loc_kod > 0
      @ j, 50 Say PadL( 'Лист учета № ' + lstr( Loc_kod ), 29 ) Color COLOR14
    Endif

    diag_screen( 0 )
    pos_read := 0

    @ ++j, 1 Say 'Учреждение' Get mlpu When .f. Color CDATACSAY
    @ Row(), Col() + 2 Say 'Отделение' Get motd When .f. Color CDATACSAY
    //
    @ ++j, 1 Say 'ФИО' Get mfio_kart ;
      reader {| x| menu_reader( x, { {| k, r, c| get_fio_kart( k, r, c ) } }, A__FUNCTION, , , .f. ) } ;
      valid {| g, o| update_get( 'mkomu' ), update_get( 'mcompany' ), ;
      update_get( 'mspolis' ), update_get( 'mnpolis' ), ;
      update_get( 'mvidpolis' ) }
    //
    @ ++j, 1 Say 'Принадлежность счёта' Get mkomu ;
      reader {| x| menu_reader( x, mm_komu(), A__MENUVERT, , , .f. ) } ;
      valid {| g, o| f_valid_komu( g, o ) } ;
      Color COLGET_MENU
    @ Row(), Col() + 1 Say '==>' Get mcompany ;
      reader {| x| menu_reader( x, mm_company, A__MENUVERT, , , .f. ) } ;
      When diag_screen( 2 ) .and. m1komu < 5 ;
      valid {| g| func_valid_ismo( g, m1komu, 38 ) }
    //
    @ ++j, 1 Say 'Полис ОМС: серия' Get mspolis When m1komu == 0
    @ Row(), Col() + 3 Say 'номер'  Get mnpolis When m1komu == 0
    @ Row(), Col() + 3 Say 'вид'    Get mvidpolis ;
      reader {| x| menu_reader( x, mm_vid_polis(), A__MENUVERT, , , .f. ) } ;
      When m1komu == 0 ;
      Valid func_valid_polis( m1vidpolis, mspolis, mnpolis )

    @ ++j, 1 Say 'МО прикрепления' Get mMO_PR ;
      reader {| x| menu_reader( x, get_f032_prik(), A__MENUVERT_SPACE, , , .f., , , .t., 19 ) } // с возможностью очистки по SPACE

    if glob_otd[ 3 ] == USL_OK_POLYCLINIC
      @ j, Col() + 1 Say 'Место обращения' Get mMOP ;
        reader {| x| menu_reader( x, tmp_V040, A__MENUVERT, , , .f., , , , 25 ) }
    endif

    ++j
    @ ++j, 1 Say 'Направление: дата' Get mnpr_date
    @ j, Col() + 1 Say 'из МО' Get mnpr_mo PICTURE '@S20';
      reader {| x| menu_reader( x, { {| k, r, c| f_get_mo( k, r, c ) } }, A__FUNCTION, , , .f. ) } ;
      Color COLGET_MENU
    @ j, Col() + 1 Say '№' Get mNAPR_NUM PICTURE '@S20' ;
      Color COLGET_MENU

    @ ++j, 1 Say 'Сроки лечения' Get mn_data valid {| g| f_k_data( g, 1 ) }
    @ Row(),Col() + 1 Say '-'   Get mk_data valid {| g| f_k_data( g, 2 ) }
    @ Row(), Col() + 3 Get mvzros_reb When .f. Color CDATACSAY

    ++j
    @ ++j, 1 Say '№ амб.карты (истории)' Get much_doc Picture '@!' ;
      When when_uch_doc

    @ Row(), Col() + 1 Say 'Врач' Get MTAB_NOM Pict '99999' ;
      valid {| g| v_kart_vrach( g, .t. ) } When diag_screen( 2 )
    @ Row(), Col() + 1 Get mvrach When .f. Color COLOR14

    @ ++j, 1 Say 'Основной диагноз' Get mkod_diag Picture pic_diag ;
      reader {| o| mygetreader( o, bg ) } ;
      When when_diag() ;
      valid {|| val1_10diag( .t., .t., .t., mk_data, mpol, .t. ) }

    @ ++j, 1 Say 'Профиль мед.помощи' Get mprofil ;
      When .f. Color CDATACSAY ;
      valid {|| val1_10diag( .t., .t., .t., mk_data, mpol, .t. ) }

    @ j, 50 Say 'профиль МЗ РФ' Get mPROFIL_M ;
      reader {| x| menu_reader( x, tmp_M003, A__MENUVERT, , , .f., , , , 15 ) }

    if Year( mk_data ) >= 2024
      @ ++j, 1 Say 'Использование высокотехнологичного оборудования' Get mvto ;
        reader {| x| menu_reader( x, arr_NO_YES(), A__MENUVERT, , , .f. ) }
    endif

    @ ++j, 1 Say 'Вид реабилитации' Get mvidreab ;
      reader {| x| menu_reader( x, type_reabilitacia( m1vto ), A__MENUVERT, , , .f. ) }

    @ ++j, 1 Say 'Шкала Реабилитационной Маршрутизации' Get mshrm ;
      reader {| x| menu_reader( x, type_shrm_reabilitacia( m1vto ), A__MENUVERT, , , .f. ) } ;
      When diag_screen( 2 ) // очистим сообщение о диагнозе

    @ ++j, 1 Say 'Результат обращения' Get mrslt ;
      reader {| x| menu_reader( x, list_rslt, A__MENUVERT, , , .f. ) } ;
      valid {| g, o| f_valid_rslt( g, o ) }

    @ ++j, 1 Say 'Исход заболевания' Get mishod ;
      reader {| x| menu_reader( x, list_ishod, A__MENUVERT, , , .f. ) }

    @ MaxRow() -1, 55 Say 'Сумма лечения' Color COLOR1
    @ Row(), Col() + 1 Say lput_kop( mcena_1 ) Color COLOR8

    If !Empty( a_smert )
      n_message( a_smert, , 'GR+/R', 'W+/R', , , 'G+/R' )
    Endif

    @ MaxRow(), 0 Say PadC( '<Esc> - выход;  <PgDn> - запись;  <F1> - помощь', MaxCol() + 1 ) Color COLOR0
    mark_keys( { '<F1>', '<Esc>', '<PgDn>' }, 'R/BG' )

    count_edit += myread(, @pos_read )

    k := f_alert( { PadC( 'Выберите действие', 60, '.' ) }, ;
      { ' Выход без записи ', ' Запись ', ' Возврат в редактирование ' }, ;
      iif( LastKey() == K_ESC, 1, 2 ), 'W+/N', 'N+/N', MaxRow() -2, , 'W+/N,N/BG' )

    If k == 3
      Loop
    Elseif k == 2
      // проверки и запись
      If m1vidreab == 0
        func_error( 4, 'Не выбран вид реабилитации.' )
        Loop
      Endif
      If m1shrm == 0
        func_error( 4, 'Не выбрана шкала реабилитации.' )
        Loop
      Endif
      If Empty( mn_data )
        func_error( 4, 'Не введена дата начала лечения.' )
        Loop
      Endif
      If Empty( mk_data )
        func_error( 4, 'Не введена дата окончания лечения.' )
        Loop
      Endif
      If Empty( mkod_diag )
        func_error( 4, 'Не введен шифр основного заболевания.' )
        Loop
      Endif
      If Empty( CharRepl( '0', much_doc, Space( 10 ) ) )
        func_error( 4, 'Не заполнен номер амбулаторной карты (истории болезни)' )
        Loop
      Endif
      If m1komu < 5 .and. Empty( m1company )
        If m1komu == 0
          s := 'СМО'
        Elseif m1komu == 1
          s := 'компании'
        else
          s := 'комитета/МО'
        Endif
        func_error( 4, 'Не заполнено наименование ' + s )
        Loop
      Endif
      If m1komu == 0 .and. Empty( mnpolis )
        func_error( 4, 'Не заполнен номер полиса' )
        Loop
      Endif
      err_date_diap( mn_data, 'Дата начала лечения' )
      err_date_diap( mk_data, 'Дата окончания лечения' )
      RestScreen( buf )
      message_save_LU()
//      mywait( 'Ждите. Производится запись листа учёта ...' )

      make_diagp( 2 )  // сделать 'пятизначные' диагнозы
      use_base( 'human' )
      If Loc_kod > 0
        find ( Str( Loc_kod, 7 ) )
        mkod := Loc_kod
        g_rlock( 'forever' )
      Else
        add1rec( 7 )
        mkod := RecNo()
        Replace human->kod With mkod
      Endif
      Select HUMAN_
      Do While human_->( LastRec() ) < mkod
        human_->( dbAppend() )      //  Append Blank
      Enddo
      Goto ( mkod )
      g_rlock( 'forever' )
      //
      Select HUMAN_2
      Do While human_2->( LastRec() ) < mkod
        human_2->( dbAppend() )      //  Append Blank
      Enddo
      Goto ( mkod )
      g_rlock( 'forever' )

      If IsBit( mem_oms_pole, 1 )  // 'сроки лечения',;  1
        st_N_DATA := MN_DATA
        st_K_DATA := MK_DATA
      Endif
      If IsBit( mem_oms_pole, 2 )  // 'леч.врач',;       2
        st_VRACH := m1vrach
      Endif
      If IsBit( mem_oms_pole, 3 )  // 'осн.диагноз',;    3
        SKOD_DIAG := SubStr( MKOD_DIAG, 1, 5 )
      Endif
      If IsBit( mem_oms_pole, 5 )  // 'результат',;      5
        st_RSLT := m1rslt
      Endif
      If IsBit( mem_oms_pole, 6 )  // 'исход',;          6
        st_ISHOD := m1ishod
      Endif
      If IsBit( mem_oms_pole, 7 )  // место обращения (посещения) tmp_V040  7
        st_MOP := m1MOP
      endif
      glob_perso := mkod
      If m1komu == 0
        msmo := lstr( m1company )
        m1str_crb := 0
      Else
        msmo := ''
        m1str_crb := m1company
      Endif
      //
      human->kod_k      := glob_kartotek
      human->TIP_H      := mtip_h
      human->FIO        := MFIO          // Ф.И.О. больного
      human->POL        := MPOL          // пол
      human->DATE_R     := MDATE_R       // дата рождения больного
      human->VZROS_REB  := M1VZROS_REB   // 0-взрослый, 1-ребенок, 2-подросток
      human->ADRES      := MADRES        // адрес больного
      human->MR_DOL     := MMR_DOL       // место работы или причина безработности
      human->RAB_NERAB  := M1RAB_NERAB   // 0-работающий, 1-неработающий
      human->VZ         := M1VZ          // Вид занятости, указывается в соответствии со справочником V039 ФФОМС
      human->KOD_DIAG   := MKOD_DIAG     // шифр 1-ой осн.болезни
      human->KOMU       := M1KOMU        // от 0 до 5
      human_->SMO       := msmo
      human->STR_CRB    := m1str_crb
      human->POLIS      := make_polis( mspolis, mnpolis ) // серия и номер страхового полиса
      human->LPU        := M1LPU         // код учреждения
      human->OTD        := M1OTD         // код отделения
      human->UCH_DOC    := MUCH_DOC      // вид и номер учетного документа
      human->N_DATA     := MN_DATA       // дата начала лечения
      human->K_DATA     := MK_DATA       // дата окончания лечения
      human->CENA       := MCENA_1       // стоимость лечения
      human->CENA_1     := MCENA_1       // стоимость лечения
      human->PROFIL_M   := m1profil_m
      human->MOP        := m1MOP
      human->MO_PR      := m1MO_PR

      if ! Empty( mNAPR_NUM )
        set_NAPR_MO( human->kod, _NPR_LECH, mNAPR_NUM )
      else
        del_NAPR_MO( human->kod, _NPR_LECH )
      endif

      human_->VPOLIS    := m1vidpolis
      human_->SPOLIS    := LTrim( mspolis )
      human_->NPOLIS    := LTrim( mnpolis )
      human_->OKATO     := '' // это поле вернётся из ТФОМС в случае иногороднего
      human_->USL_OK    := m1USL_OK
      human_->PROFIL    := m1PROFIL
      human_->NPR_MO    := m1NPR_MO
      human_->RSLT_NEW  := m1rslt
      human_->ISHOD_NEW := m1ishod
      human_->VRACH     := m1vrach
      human_->PRVS      := m1prvs
      human_->OPLATA    := 0 // уберём '2', если отредактировали запись из реестра СП и ТК
      human_->ST_VERIFY := 0 // снова ещё не проверен
      If Loc_kod == 0  // при добавлении
        human_->ID_PAC    := mo_guid( 1, human_->( RecNo() ) )
        human_->ID_C      := mo_guid( 2, human_->( RecNo() ) )
        human_->SUMP      := 0
        human_->SANK_MEK  := 0
        human_->SANK_MEE  := 0
        human_->SANK_EKMP := 0
        human_->REESTR    := 0
        human_->REES_ZAP  := 0
        human->schet      := 0
        human_->SCHET_ZAP := 0
        human->kod_p   := kod_polzovat    // код оператора
        human->date_e  := c4sys_date
      Else // при редактированиии
        human_->kod_p2  := kod_polzovat    // код оператора
        human_->date_e2 := c4sys_date
      Endif
      human_2->NPR_DATE := mNPR_DATE

      human_2->PC5    := arr2list( { m1vidreab, m1shrm, m1vto }, .t. )

      Private fl_nameismo := .f.
      If m1komu == 0 .and. m1company == 34
        human_->OKATO := m1okato // ОКАТО субъекта РФ территории страхования
        If Empty( m1ismo )
          If !Empty( mnameismo )
            fl_nameismo := .t.
          Endif
        Else
          human_->SMO := m1ismo  // заменяем '34' на код иногородней СМО
        Endif
      Endif
      If fl_nameismo .or. rec_inogSMO > 0
        g_use( dir_server() + 'mo_hismo', , 'SN' )
        Index On Str( FIELD->kod, 7 ) to ( cur_dir() + 'tmp_ismo' )
        find ( Str( mkod, 7 ) )
        If Found()
          If fl_nameismo
            g_rlock( 'forever' )
            sn->smo_name := mnameismo
          Else
            deleterec( .t. )
          Endif
        Else
          If fl_nameismo
            addrec( 7 )
            sn->kod := mkod
            sn->smo_name := mnameismo
          Endif
        Endif
      Endif
      write_work_oper( glob_task, OPER_LIST, iif( Loc_kod == 0, 1, 2 ), 1, count_edit )
      fl_write_sluch := .t.
      dbCloseAll()
      stat_msg( 'Запись завершена!', .f. )
    Endif
    Exit
  Enddo
  dbCloseAll()
  diag_screen( 2 )
  SetColor( tmp_color )
  RestScreen( buf )

  If fl_write_sluch // если записали
    defenition_usluga_med_reab( mkod, m1vidreab, m1shrm, m1vto )
    If Type( 'fl_edit_oper' ) == 'L' // если находимся в режиме добавления случая
      fl_edit_oper := .t.  // проверку запустим при выходе из набивания услуг
    Else // иначе запускаем проверку
      If ( mcena_1 > 0 ) .and. !Empty( Val( msmo ) )
        verify_oms_sluch( glob_perso )
      Endif
    Endif
  Endif

  Return Nil
