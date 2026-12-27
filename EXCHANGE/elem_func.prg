// функции для формирования элемента реестра пацентов
#include 'common.ch'
#include 'inkey.ch'
#include 'function.ch'
#include 'edit_spr.ch'
#include 'chip_mo.ch'

// 22.12.26
function tag_telemedicina( oSl, aUslugi )

  local sTMK := '0'

  if ( AScan( aUslugi, '2.81.69') > 0 )
    sTMK := '1' // консультация (консилиум врачей) с применением телемедицинских технологий
                // при дистанционном взаимодействии медицинских работников между собой
                // при оказании медицинской помощи в экстренной, неотложной и плановой формах
  elseif ( AScan( aUslugi, '2.81.68') > 0 )
    sTMK := '3' // дистанционное взаимодействии медицинских работников с пациентами или их законными представителями при оказании медицинской помощи
  elseif ( AScan( aUslugi, '60.17.1') > 0 ) .or. ( AScan( aUslugi, '60.17.2') > 0 )
    sTMK := '4' // дистанционное медицинское наблюдение за состоянием здоровья пациента
  endif
  mo_add_xml_stroke( oSL, 'TMK', sTMK )

  return nil

// 26.12.26
function tag_consilium( oSl, nyear )

  local oCONS

  // заполним сведения о консилиумах для XML-документа
  oCONS := oSL:add( hxmlnode():new( 'CONS' ) ) // консилиумов м.б.несколько (но у нас один)
  mo_add_xml_stroke( oCONS, 'PR_CONS', lstr( onkco->PR_CONS ) )
  If !Empty( onkco->DT_CONS )
    if nyear < 2027 .or. ( nyear >= 2027 .and. eq_any( onkco->PR_CONS, 1, 2, 3, 5 ) )
      mo_add_xml_stroke( oCONS, 'DT_CONS', date2xml( onkco->DT_CONS ) )
    endif
  Endif

  return nil

// 27.12.26
function tag_onk_sl( oSl, nyear )

  local oONK_SL, oDIAG, oPROT, oONK, j
  local arr_onkdi, arr_onkpr, arr_onk_usl

  arr_onkdi := collect_schet_onkdi()
  arr_onkpr := collect_schet_onkpr()
  arr_onk_usl := collect_schet_onkusl( nyear )

  // заполним сведения об онкологии для XML-документа
  oONK_SL := oSL:add( hxmlnode():new( 'ONK_SL' ) )
  mo_add_xml_stroke( oONK_SL, 'DS1_T', lstr( onksl->DS1_T ) )
  If Between( onksl->DS1_T, convertDS1_T( nyear, 0 ), convertDS1_T( nyear, 4 ) )
    If ! Empty( onksl->STAD )
      mo_add_xml_stroke( oONK_SL, 'STAD', lstr( onksl->STAD ) )
    Endif
    if nyear < 2027  // С 2027 года исключены из ПУМП
      If onksl->DS1_T == 0 .and. human->vzros_reb == 0
        If ! Empty( onksl->ONK_T )
          mo_add_xml_stroke( oONK_SL, 'ONK_T', lstr( onksl->ONK_T ) )
        Endif
        If ! Empty( onksl->ONK_N )
          mo_add_xml_stroke( oONK_SL, 'ONK_N', lstr( onksl->ONK_N ) )
        Endif
        If ! Empty( onksl->ONK_M )
          mo_add_xml_stroke( oONK_SL, 'ONK_M', lstr( onksl->ONK_M ) )
        Endif
      Endif
    endif
    if onksl->MTSTZ == 1
      if nyear < 2027
        If Between( onksl->DS1_T, 1, 2 )
          mo_add_xml_stroke( oONK_SL, 'MTSTZ', lstr( onksl->MTSTZ ) )
        Endif
      else
        If Between( onksl->DS1_T, 2, 3 )
          mo_add_xml_stroke( oONK_SL, 'MTSTZ', '2' )
        Endif
      endif
    endif
//    If Between( onksl->DS1_T, iif( nyear < 2027, 1, 2 ), iif( nyear < 2027, 2, 3 ) ) .and. onksl->MTSTZ == 1
//      mo_add_xml_stroke( oONK_SL, 'MTSTZ', lstr( onksl->MTSTZ ) )
//    Endif
  Endif
  If eq_ascan( arr_onk_usl, 3, 4 )
    mo_add_xml_stroke( oONK_SL, 'SOD', lstr( onksl->sod, 6, 2 ) )
    mo_add_xml_stroke( oONK_SL, 'K_FR', lstr( onksl->k_fr ) )
  Endif
  If eq_ascan( arr_onk_usl, 2, 4 )
    mo_add_xml_stroke( oONK_SL, 'WEI', lstr( onksl->WEI, 5, 1 ) )
    mo_add_xml_stroke( oONK_SL, 'HEI', lstr( onksl->HEI ) )
    mo_add_xml_stroke( oONK_SL, 'BSA', lstr( onksl->BSA, 5, 2 ) )
  Endif

  For j := 1 To Len( arr_onkdi )

    if nyear < 2027 .or. ( nyear >= 2027 .and. eq_any( human_->USL_OK, 1, 2 ) .and. ;
        Between( onksl->DS1_T, 1, 3 ) )

      If ! Empty( arr_onkdi[ j, 1 ] ) // только если заполнена дата исследования
        // заполним сведения о диагностических услугах для XML-документа
        oDIAG := oONK_SL:add( hxmlnode():new( 'B_DIAG' ) )
        mo_add_xml_stroke( oDIAG, 'DIAG_DATE', date2xml( arr_onkdi[ j, 1 ] ) )
        mo_add_xml_stroke( oDIAG, 'DIAG_TIP', lstr( arr_onkdi[ j, 2 ] ) )
        mo_add_xml_stroke( oDIAG, 'DIAG_CODE', lstr( arr_onkdi[ j, 3 ] ) )
        If arr_onkdi[ j, 4 ] > 0
          mo_add_xml_stroke( oDIAG, 'DIAG_RSLT', lstr( arr_onkdi[ j, 4 ] ) )
        Endif
        mo_add_xml_stroke( oDIAG, 'REC_RSLT', '1' )
      Endif
    endif
  Next j
  For j := 1 To Len( arr_onkpr )
    // заполним сведения о противоказаниях и отказах для XML-документа
    oPROT := oONK_SL:add( hxmlnode():new( 'B_PROT' ) )
    mo_add_xml_stroke( oPROT, 'PROT', lstr( arr_onkpr[ j, 1 ] ) )
    mo_add_xml_stroke( oPROT, 'D_PROT', date2xml( arr_onkpr[ j, 2 ] ) )
  Next j
  If human_->USL_OK < 3 .and. iif( human_2->VMP == 1, .t., Between( onksl->DS1_T, convertDS1_T( nyear, 0 ), convertDS1_T( nyear, 2 ) ) ) .and. Len( arr_onk_usl ) > 0
    Select ONKUS
    onkus->( dbSeek( Str( human->kod, 7 ) ) )   //  find ( Str( human->kod, 7 ) )
    Do While onkus->kod == human->kod .and. ! onkus->( Eof() )
      If Between( onkus->USL_TIP, 1, 5 )
        // заполним сведения об услуге прилечении онкологического больного для XML-документа
        oONK := oONK_SL:add( hxmlnode():new( 'ONK_USL' ) )
        mo_add_xml_stroke( oONK, 'USL_TIP', lstr( onkus->USL_TIP ) )
        If onkus->USL_TIP == 1  // Хирургическое лечение
          mo_add_xml_stroke( oONK, 'HIR_TIP', lstr( onkus->HIR_TIP ) )
        Endif
        If onkus->USL_TIP == 2  // Лекарственная противоопухолевая терапия
          mo_add_xml_stroke( oONK, 'LEK_TIP_L', lstr( onkus->LEK_TIP_L ) )
          mo_add_xml_stroke( oONK, 'LEK_TIP_V', lstr( onkus->LEK_TIP_V ) )
        Endif
        If eq_any( onkus->USL_TIP, 3, 4 ) // Лучевая терапия или Химиолучевая терапия
          mo_add_xml_stroke( oONK, 'LUCH_TIP', lstr( onkus->LUCH_TIP ) )
        Endif
        If eq_any( onkus->USL_TIP, 2, 4 ) // Лекарственная противоопухолевая терапия или Химиолучевая терапия
          tag_lek_pr_zno( oONK, human->k_data, human->( RecNo() ), human->kod )

          If onkus->PPTR > 0
            mo_add_xml_stroke( oONK, 'PPTR', '1' )
          Endif
        Endif
      Endif
      Select ONKUS
      onkus->( dbSkip() )
    Enddo
  Endif

  return nil

// 19.12.26
function tag_block_vmp( oSl, nyear )

  if nyear >= 2027
    // TODO - разобраться и добавить
  else
    mo_add_xml_stroke( oSL, 'VID_HMP', human_2->VIDVMP )
    mo_add_xml_stroke( oSL, 'METOD_HMP', lstr( human_2->METVMP ) )
  endif

  return nil

// 21.03.26
function tag_pacient( oZap, p_tip_reestr )

  local oPAC, cSMOname, mnovor, vozrast, next_d

  oPAC := oZAP:add( hxmlnode():new( 'PACIENT' ) )
  mo_add_xml_stroke( oPAC, 'ID_PAC', human_->ID_PAC )
  mo_add_xml_stroke( oPAC, 'VPOLIS', lstr( human_->VPOLIS ) )

  if human_->VPOLIS == 3
    If ( ( Len ( AllTrim( human_->NPOLIS ) ) == 16 ) ) .or. Len( AllTrim( kart2->kod_mis ) ) == 16
      if ! Empty( human_->NPOLIS )
        mo_add_xml_stroke( oPAC, 'ENP', AllTrim( human_->NPOLIS ) ) // Единый номер полиса единого образца
      else
        mo_add_xml_stroke( oPAC, 'ENP', kart2->kod_mis ) // Единый номер полиса единого образца
      endif
    Endif
  else
    If ! Empty( human_->SPOLIS )
      mo_add_xml_stroke( oPAC, 'SPOLIS', human_->SPOLIS )
    Endif
    mo_add_xml_stroke( oPAC, 'NPOLIS', human_->NPOLIS )
  endif

  cSMOname := schet_smoname()
  // mo_add_xml_stroke(oPAC, 'ST_OKATO' ,...) // Регион страхования
  If Empty( cSMOname )
    mo_add_xml_stroke( oPAC, 'SMO', human_->smo )
  Endif
  mo_add_xml_stroke( oPAC, 'SMO_OK', iif( Empty( human_->OKATO ), '18000', human_->OKATO ) )
  If !Empty( cSMOname )
    mo_add_xml_stroke( oPAC, 'SMO_NAM', cSMOname )
  Endif

  if p_tip_reestr == TYPE_REESTR_GENERAL // новый ПУМП на 26 год
    tag_disability( oPac )
  endif

  If human_->NOVOR == 0
    mo_add_xml_stroke( oPAC, 'NOVOR', '0' )
  Else
    mnovor := iif( human_->pol2 == 'М', '1', '2' ) + StrZero( Day( human_->DATE_R2 ), 2 ) + ;
      StrZero( Month( human_->DATE_R2 ), 2 ) + Right( lstr( Year( human_->DATE_R2 ) ), 2 ) + ;
      StrZero( human_->NOVOR, 2 )
    mo_add_xml_stroke( oPAC, 'NOVOR', mnovor )
  Endif
  if p_tip_reestr == TYPE_REESTR_GENERAL // новый ПУМП на 26 год
    If human_->USL_OK == USL_OK_HOSPITAL .and. human_2->VNR > 0
      // стационар + л/у на недоношенного ребёнка
      mo_add_xml_stroke( oPAC, 'VNOV_D', lstr( human_2->VNR ) )
    Endif
  endif

  mo_add_xml_stroke( oPAC, 'SOC', iif( Empty( kart->pc3 ), '000', kart->pc3 ) ) // в новом ПУМП указывается всегда

  If p_tip_reestr == TYPE_REESTR_DISPASER  // для реестров по диспансеризации
    otd->( dbGoto( human->OTD ) )
    if eq_any( otd->TIPLU, TIP_LU_DDS, TIP_LU_DDSOP, TIP_LU_PN, TIP_LU_PREDN, TIP_LU_PERN )
      if ( vozrast := count_years( human->date_r, human->n_data ) ) < 1 // возраст меньше года
        next_d := AddMonth( human->k_data, 1 )
      else
        next_d := AddMonth( human->k_data, 12 )
      endif
    else
      next_d := AddMonth( human->k_data, 12 )
    Endif
    mo_add_xml_stroke( oPAC, 'NEXT_D', Str( Month( next_d ), 2 ) )
  endif
  if ! Empty( human->MO_PR ) .and. ( AScan( smo_volgograd(), {| x| x[ 2 ] == Int( Val( human_->smo ) ) } ) != 0 )
    mo_add_xml_stroke( oPAC, 'MO_PR', human->MO_PR )
  endif
  if ! Empty( human->VZ ) .and. human_->USL_OK == USL_OK_POLYCLINIC   // только для медпомощи в условиях поликлиники
    mo_add_xml_stroke( oPAC, 'VZ', Str( human->VZ, 2 ) )
  endif

  return nil
  
// 21.12.26
function tag_napr_onkologiya( oSl )

  local oNAPR
  local mNPR_MO, j
  local aOnkna

  aOnkna := collect_schet_onkna()
  For j := 1 To Len( aOnkna )
    // заполним сведения о направлениях для XML-документа
    oNAPR := oSL:add( hxmlnode():new( 'NAPR' ) )
    mo_add_xml_stroke( oNAPR, 'NAPR_DATE', date2xml( aOnkna[ j, 1 ] ) )
    If !Empty( aOnkna[ j, 5 ] ) .and. !Empty( mNPR_MO := ret_mo( aOnkna[ j, 5 ] )[ _MO_KOD_FFOMS ] )
      mo_add_xml_stroke( oNAPR, 'NAPR_MO', mNPR_MO )
    Endif
    mo_add_xml_stroke( oNAPR, 'NAPR_V', lstr( aOnkna[ j, 2 ] ) )
    If aOnkna[ j, 2 ] == 3
      mo_add_xml_stroke( oNAPR, 'MET_ISSL', lstr( aOnkna[ j, 3 ] ) )
      mo_add_xml_stroke( oNAPR, 'NAPR_USL', aOnkna[ j, 4 ] )
    Endif
  Next j

  return nil

// 12.04.26
function tag_prescriptions( oSl, human_kod, mdata ) //, arr_onkna )

  local oPRESCRIPTIONS, oPRESCRIPTION
  local arr_nazn, j
  local mNPR_MO, arr_onkna

  arr_nazn := prescriptions_dispans( human_kod, Year( mdata ) )
  arr_onkna := collect_schet_onkna()

  If Len( arr_nazn ) > 0 .or. ( human->OBRASHEN == '1' .and. Len( arr_onkna ) > 0 )
    // заполним сведения о назначениях по результатам диспансеризации для XML-документа
    oPRESCRIPTION := oSL:add( hxmlnode():new( 'PRESCRIPTION' ) )
    For j := 1 To Len( arr_nazn )
      oPRESCRIPTIONS := oPRESCRIPTION:add( hxmlnode():new( 'PRESCRIPTIONS' ) )
      mo_add_xml_stroke( oPRESCRIPTIONS, 'NAZ_N', lstr( j ) )
      mo_add_xml_stroke( oPRESCRIPTIONS, 'NAZ_R', lstr( arr_nazn[ j, 1 ] ) )

      If !Empty( arr_nazn[ j, 3 ] )   // по новому ПУМП с 01.08.21
        mo_add_xml_stroke( oPRESCRIPTIONS, 'NAZ_IDDOKT', arr_nazn[ j, 3 ] )
      Endif

      If !Empty( arr_nazn[ j, 4 ] )   // по новому ПУМП с 01.08.21
        mo_add_xml_stroke( oPRESCRIPTIONS, 'NAZ_SPDOCT', arr_nazn[ j, 4 ] )
      Endif

      If eq_any( arr_nazn[ j, 1 ], 1, 2 )
        // к какому специалисту направлен
        mo_add_xml_stroke( oPRESCRIPTIONS, 'NAZ_SP', arr_nazn[ j, 2 ] ) // результат ф-ии put_prvs_to_reestr(human_->PRVS, _NYEAR)
      Elseif arr_nazn[ j, 1 ] == 3
        mo_add_xml_stroke( oPRESCRIPTIONS, 'NAZ_V', lstr( arr_nazn[ j, 2 ] ) )
      Elseif eq_any( arr_nazn[ j, 1 ], 4, 5 )
        mo_add_xml_stroke( oPRESCRIPTIONS, 'NAZ_PMP', lstr( arr_nazn[ j, 2 ] ) )
      Elseif arr_nazn[ j, 1 ] == 6
        mo_add_xml_stroke( oPRESCRIPTIONS, 'NAZ_PK', lstr( arr_nazn[ j, 2 ] ) )
      Endif
    Next j
    If human->OBRASHEN == '1' // подозрение на ЗНО
      For j := 1 To Len( arr_onkna )
        // заполним сведения о назначениях по результатам диспансеризации для XML-документа
        oPRESCRIPTIONS := oPRESCRIPTION:add( hxmlnode():new( 'PRESCRIPTIONS' ) )
        mo_add_xml_stroke( oPRESCRIPTIONS, 'NAZ_N', lstr( j + Len( arr_nazn ) ) )
        mo_add_xml_stroke( oPRESCRIPTIONS, 'NAZ_R', lstr( iif( arr_onkna[ j, 2 ] == 1, 2, arr_onkna[ j, 2 ] ) ) )

        If !Empty( arr_onkna[ j, 6 ] )   // по новому ПУМП с 01.08.21
          mo_add_xml_stroke( oPRESCRIPTIONS, 'NAZ_IDDOKT', arr_onkna[ j, 6 ] )
        Endif

        If !Empty( arr_onkna[ j, 7 ] )   // по новому ПУМП с 01.08.21
          mo_add_xml_stroke( oPRESCRIPTIONS, 'NAZ_SPDOCT', arr_onkna[ j, 7 ] )
        Endif

        If arr_onkna[ j, 2 ] == 1 // направление к онкологу
          mo_add_xml_stroke( oPRESCRIPTIONS, 'NAZ_SP', iif( human->VZROS_REB == 0, '41', '19' ) ) // спец-ть онкология или детская онкология
        Else // == 3 на дообследование
          mo_add_xml_stroke( oPRESCRIPTIONS, 'NAZ_V', lstr( arr_onkna[ j, 3 ] ) )
          mo_add_xml_stroke( oPRESCRIPTIONS, 'NAZ_USL', arr_onkna[ j, 4 ] )
        Endif
        mo_add_xml_stroke( oPRESCRIPTIONS, 'NAPR_DATE', date2xml( arr_onkna[ j, 1 ] ) )
        If !Empty( arr_onkna[ j, 5 ] ) .and. !Empty( mNPR_MO := ret_mo( arr_onkna[ j, 5 ] )[ _MO_KOD_FFOMS ] )
          mo_add_xml_stroke( oPRESCRIPTIONS, 'NAPR_MO', mNPR_MO )
        Endif
      Next j
    Endif
  Endif

  return nil

// 21.03.26
function tag_lek_pr_zno( oONK, mdata, human_recno, mkod_human )

  // тэг Сведения о примененных лекарственных препаратах при химиотерапевтическом или химиолучевом лечении
  // добавим в xml-документ информацию о лекарственных препаратах

  local oLEK, oINJ, arrLP, aRegnum, i, iLekPr
  local old_lek, old_sh

  If mdata >= 0d20250101
    arrLP := collect_lek_pr( human_recno )
    If Len( arrLP ) > 0
      aRegnum := unique_val_in_array( arrLP, 3 ) // получим уникальные REGNUM
      For i := 1 To Len( aRegnum )
        // Соберем типы лек. препаратов
        // заполним сведения о примененных лекарственных препаратах при лечении онкологического больного для XML-документа
        oLEK := oONK:add( hxmlnode():new( 'LEK_PR' ) )
        mo_add_xml_stroke( oLEK, 'REGNUM', aRegnum[ i, 3 ] )
        mo_add_xml_stroke( oLEK, 'REGNUM_DOP', ;
          get_sootv_n021( aRegnum[ i, 2 ], aRegnum[ i, 3 ], mdata )[ 7 ] )
        mo_add_xml_stroke( oLEK, 'CODE_SH', aRegnum[ i, 2 ] )
        For iLekPr := 1 To Len( arrLp )
          If arrLP[ iLekPr, 3 ] == aRegnum[ i, 3 ]
            oINJ := oLek:add( hxmlnode():new( 'INJ' ) )
            mo_add_xml_stroke( oINJ, 'DATE_INJ', date2xml( arrLP[ iLekPr, 1 ] ) )
            mo_add_xml_stroke( oINJ, 'KV_INJ', Str( arrLP[ iLekPr, 5 ], 8, 3 ) )
            mo_add_xml_stroke( oINJ, 'KIZ_INJ', Str( arrLP[ iLekPr, 9 ], 8, 3 ) )
            mo_add_xml_stroke( oINJ, 'S_INJ', Str( arrLP[ iLekPr, 10 ], 15, 6 ) )
            mo_add_xml_stroke( oINJ, 'SV_INJ', ;
              Str( arrLP[ iLekPr, 5 ] * arrLP[ iLekPr, 10 ], 15, 2 ) )
            mo_add_xml_stroke( oINJ, 'SIZ_INJ', ;
              Str( arrLP[ iLekPr, 9 ] * arrLP[ iLekPr, 10 ], 15, 2 ) )
            mo_add_xml_stroke( oINJ, 'RED_INJ', Str( arrLP[ iLekPr, 11 ], 1, 0 ) )
          Endif
        Next
      Next
    Endif
  Else
    old_lek := Space( 6 )
    old_sh := Space( 10 )
    ONKLE->( dbSeek( Str( mkod_human, 7 ) ) )
    Do While ONKLE->kod == mkod_human .and. ! ONKLE->( Eof() )
      If !( old_lek == ONKLE->REGNUM .and. old_sh == ONKLE->CODE_SH )
        // заполним сведения о примененных лекарственных препаратах при лечении онкологического больного для XML-документа
        oLEK := oONK:add( hxmlnode():new( 'LEK_PR' ) )
        mo_add_xml_stroke( oLEK, 'REGNUM', ONKLE->REGNUM )
        mo_add_xml_stroke( oLEK, 'CODE_SH', ONKLE->CODE_SH )
      Endif
      // цикл по датам приёма данного лекарства
      mo_add_xml_stroke( oLEK, 'DATE_INJ', date2xml( ONKLE->DATE_INJ ) )
      old_lek := ONKLE->REGNUM
      old_sh := ONKLE->CODE_SH
      ONKLE->( dbSkip() )
    Enddo
  Endif
  return nil

// 21.03.26
function tag_lek_pr( oSl, mkod_human )

  // тэг Сведения о введенных лекарственных препаратах (за исключением случаев оказания высокотехнологичной медицинской помощи и 
  // медицинской помощи при ЗНО)
  // добавим в xml-документ информацию о лекарственных препаратах

  local oLEK, oDOSE
  local arrLP, row

  arrLP := collect_lek_pr( mkod_human )
  If Len( arrLP ) != 0
    For Each row in arrLP
      oLEK := oSL:add( hxmlnode():new( 'LEK_PR' ) )
      mo_add_xml_stroke( oLEK, 'DATA_INJ', date2xml( row[ 1 ] ) )
      mo_add_xml_stroke( oLEK, 'CODE_SH', row[ 8 ] )
      If ! Empty( row[ 3 ] )
        mo_add_xml_stroke( oLEK, 'REGNUM', row[ 3 ] )
        // mo_add_xml_stroke(oLEK, 'CODE_MARK', '')  // для дальнейшего использования
        oDOSE := oLEK:add( hxmlnode():new( 'LEK_DOSE' ) )
        mo_add_xml_stroke( oDOSE, 'ED_IZM', Str( row[ 4 ], 3, 0 ) )
        mo_add_xml_stroke( oDOSE, 'DOSE_INJ', Str( row[ 5 ], 8, 2 ) )
        mo_add_xml_stroke( oDOSE, 'METHOD_INJ', Str( row[ 6 ], 3, 0 ) )
        mo_add_xml_stroke( oDOSE, 'COL_INJ', Str( row[ 7 ], 5, 0 ) )
      Endif
    Next
  Endif
  return nil

// 21.03.26
function tag_med_dev( oUsl, human_kod, mohu_recno )

  // тэг о Сведения о медицинских изделиях, имплантируемых в организм человека

  local oMED_DEV, row

  For Each row in collect_implantant( human_kod, mohu_recNo )
    oMED_DEV := oUSL:add( hxmlnode():new( 'MED_DEV' ) )
    mo_add_xml_stroke( oMED_DEV, 'DATE_MED', date2xml( row[ 3 ] ) )
    mo_add_xml_stroke( oMED_DEV, 'CODE_MEDDEV', lstr( row[ 4 ] ) )
    mo_add_xml_stroke( oMED_DEV, 'NUMBER_SER', AllTrim( row[ 5 ] ) )
  Next
  return nil

// 21.03.26
// тэг о мед. работниках выполнивших услугу
function tag_mr_usl_n( oUsl, nyear, number, prvs, snils )

  local oMR_USL_N

  oMR_USL_N := oUSL:add( hxmlnode():new( 'MR_USL_N' ) )
  mo_add_xml_stroke( oMR_USL_N, 'MR_N', lstr( number ) )   // пока ставим 1 исполнитель
  mo_add_xml_stroke( oMR_USL_N, 'PRVS', put_prvs_to_reestr( prvs, nyear ) )
  mo_add_xml_stroke( oMR_USL_N, 'CODE_MD', snils )
  return nil

// 17.11.26
// тэг добавляется только для реестров 1 типа и помощь в условиях дневного
// и кругосуточного стационара
function tag_ksg( oSl, lshifr_zak_sl, mdata, is_oncology )

  Local dPUMPver40 := 0d20240301
  local oKSG, oSLk
  Local akslp, iAKSLP, tKSLP, cKSLP // массив, счетчик для цикла по КСЛП
  Local akiro

  // заполним сведения о КСГ для XML-документа
  akslp := {}
  akiro := {}
  oKSG := oSL:add( hxmlnode():new( 'KSG_KPG' ) )
  mo_add_xml_stroke( oKSG, 'N_KSG', lshifr_zak_sl )

  If mdata >= dPUMPver40   // дата окончания случая после 01.03.24
    mo_add_xml_stroke( oKSG, 'K_ZP', '1' )  // пока ставим 1
  Endif

  If !Empty( human_2->pc3 ) .and. !Left( human_2->pc3, 1 ) == '6' // кроме 'старости'
    mo_add_xml_stroke( oKSG, 'CRIT', human_2->pc3 )
  Elseif is_oncology  == 2
    If !Empty( onksl->crit ) .and. !( AllTrim( onksl->crit ) == 'нет' )
      mo_add_xml_stroke( oKSG, 'CRIT', onksl->crit )
    Endif
    If !Empty( onksl->crit2 )
      mo_add_xml_stroke( oKSG, 'CRIT', onksl->crit2 )  // второй критерий
    Endif
  Endif
  If !Empty( human_2->ADD_CRIT )
    mo_add_xml_stroke( oKSG, 'CRIT', human_2->ADD_CRIT )
  endif

  If ! Empty( human_2->pc1 )
    akslp := list2arr( human_2->pc1 )
  Endif

  mo_add_xml_stroke( oKSG, 'SL_K', iif( Empty( akslp ), '0', '1' ) )
  If !Empty( akslp )
    // заполним сведения о КСГ для XML-документа
    If Year( human->K_DATA ) >= 2021     // 02.02.21 Байкин
      tKSLP := getkslptable( human->K_DATA )

      mo_add_xml_stroke( oKSG, 'IT_SL', lstr( ret_koef_kslp_21_xml( akslp, tKSLP, Year( human->K_DATA ) ), 7, 5 ) )

      For iAKSLP := 1 To Len( akslp )
        If ( cKSLP := AScan( tKSLP, {| x| x[ 1 ] == akslp[ iAKSLP ] } ) ) > 0
          oSLk := oKSG:add( hxmlnode():new( 'SL_KOEF' ) )
          mo_add_xml_stroke( oSLk, 'IDSL', 'sl' + StrZero( akslp[ iAKSLP ], 3, 0 ) )
          mo_add_xml_stroke( oSLk, 'VAL_C', Transform( tKSLP[ cKSLP, 4 ], '@L 9.99' ) )
        Endif
      Next
    Else
    Endif
  Endif

  If ! Empty( human_2->pc2 )
    akiro := list2arr( human_2->pc2 )
  Endif
  If ! Empty( akiro )
    // заполним сведения о КИРО для XML-документа
    mo_add_xml_stroke( oKSG, 'PR_PR', lstr( akiro[ 1 ] ) )
    mo_add_xml_stroke( oKSG, 'KOEF_PR', lstr( akiro[ 2 ], 7, 5 ) )
  Endif
  return nil

// 21.03.26
function tag_disability( oPac )

  // тэг добавляется только для реестров 1 типа и амбулаторно-поликлинической помощи в
  // учреждениях имеющих прикрепленное население
  
  Local tmpSelect

  if Between( kart_->INVALID, 1, 4 )                   // инвалид
    tmpSelect := Select()
    dbSelectArea( 'INV' )
    inv->( dbSeek( Str( human->kod_k, 7 ) ) )
    If inv->( Found() ) .and. ! ( empty( inv->DATE_INV ) .or. Empty( inv->PRICH_INV ) )
      // дата начала лечения отстоит от даты первичного установления инвалидности не более чем на год
      if ( inv->DATE_INV < human->n_data .and. human->n_data <= AddMonth( inv->DATE_INV, 12 ) )
        // ПУМП от 22.12.25 № 04-18-23
        mo_add_xml_stroke( oPAC, 'INV', lstr( kart_->invalid ) )   // группа инвалидности при первичном признании застрахованного лица инвалидом
      endif
    Endif
    Select( tmpSelect )
  Endif
  return nil

// 20.08.25
Function schet_smoname()

  Local cRet

  cRet := ''
  If AllTrim( human_->smo ) == '34'
    cRet := ret_inogsmo_name( 2 )
  Endif

  Return cRet

// 19.08.25
Function schet_is_oncology( p_tip_reestr, /*@*/is_oncology_smp )

  is_oncology_smp := 0

  Return iif( p_tip_reestr == TYPE_REESTR_DISPASER, 0, f_is_oncology( 1, @is_oncology_smp ) )

// 21.12.26
Function collect_schet_onkna()

  Local aOnkna, tmpSelect

  tmpSelect := Select()
  aOnkna := {}
  dbSelectArea( 'ONKNA' )
  onkna->( dbSeek( Str( human->kod, 7 ) ) )
  Do While onkna->kod == human->kod .and. !onkna->( Eof() )
    P2TABN->( dbGoto( onkna->KOD_VR ) )
    If !( P2TABN->( Eof() ) ) .and. !( P2TABN->( Bof() ) )
      mosu->( dbGoto( onkna->U_KOD ) )
      AAdd( aOnkna, { onkna->NAPR_DATE, onkna->NAPR_V, onkna->MET_ISSL, mosu->shifr1, onkna->NAPR_MO, P2TABN->snils, lstr( ret_prvs_v015tov021( P2TABN->PRVS_NEW ) ) } )
    Else
      mosu->( dbGoto( onkna->U_KOD ) )
      AAdd( aOnkna, { onkna->NAPR_DATE, onkna->NAPR_V, onkna->MET_ISSL, mosu->shifr1, onkna->NAPR_MO, '', '' } )
    Endif
    onkna->( dbSkip() )
  Enddo
  Select( tmpSelect )

  Return aOnkna

// 19.08.25
Function collect_schet_onkco()

  Local arr_onkco, tmpSelect

  tmpSelect := Select()
  arr_onkco := {}
  dbSelectArea( 'ONKCO' )
  onkco->( dbSeek( Str( human->kod, 7 ) ) )
  Select( tmpSelect )

  Return arr_onkco

// 19.08.25
Function collect_schet_onksl()

  Local arr_onksl, tmpSelect

  tmpSelect := Select()
  arr_onksl := {}
  dbSelectArea( 'ONKSL' )
  onksl->( dbSeek( Str( human->kod, 7 ) ) )
  Select( tmpSelect )

  Return arr_onksl

// 19.08.25
Function collect_schet_onkdi()

  Local arr_onkdi, tmpSelect

  tmpSelect := Select()
  arr_onkdi := {}
  dbSelectArea( 'ONKSL' )
  onksl->( dbSeek( Str( human->kod, 7 ) ) )

  If eq_any( onksl->b_diag, 98, 99 )
    dbSelectArea( 'ONKDI' )
    onkdi->( dbSeek( Str( human->kod, 7 ) ) )
    Do While onkdi->kod == human->kod .and. !Eof()
      AAdd( arr_onkdi, { onkdi->DIAG_DATE, onkdi->DIAG_TIP, onkdi->DIAG_CODE, onkdi->DIAG_RSLT } )
      onkdi->( dbSkip() )
    Enddo
  Endif
  Select( tmpSelect )

  Return arr_onkdi

// 19.08.25
Function collect_schet_onkpr()

  Local arr_onkpr, tmpSelect

  tmpSelect := Select()
  arr_onkpr := {}
  dbSelectArea( 'ONKSL' )
  onksl->( dbSeek( Str( human->kod, 7 ) ) )

  If human_->USL_OK < 3 // противопоказания по лечению только в стационаре и дневном стационаре
    dbSelectArea( 'ONKPR' )
    onkpr->( dbSeek( Str( human->kod, 7 ) ) )
    Do While onkpr->kod == human->kod .and. ! onkpr->( Eof() )
      AAdd( arr_onkpr, { onkpr->PROT, onkpr->D_PROT } )
      onkpr->( dbSkip() )
    Enddo
  Endif
  If eq_any( onksl->b_diag, 0, 7, 8 ) .and. AScan( arr_onkpr, {| x| x[ 1 ] == onksl->b_diag } ) == 0
    // добавим отказ,не показано,противопоказано по гистологии
    AAdd( arr_onkpr, { onksl->b_diag, human->n_data } )
  Endif
  Select( tmpSelect )

  Return arr_onkpr

// 27.12.26
Function collect_schet_onkusl( nyear )

  Local arr_onkusl, tmpSelect

  tmpSelect := Select()
  arr_onkusl := {}
  If iif( human_2->VMP == 1, .t., Between( onksl->DS1_T, convertDS1_T( nyear, 0 ), convertDS1_T( nyear, 2 ) ) )
    dbSelectArea( 'ONKUS' )
    onkus->( dbSeek( Str( human->kod, 7 ) ) )
    Do While onkus->kod == human->kod .and. !onkus->( Eof() )
      If Between( onkus->USL_TIP, 1, 5 )
        AAdd( arr_onkusl, onkus->USL_TIP )
      Endif
      onkus->( dbSkip() )
    Enddo
  Endif
  Select( tmpSelect )

  Return arr_onkusl

// 19.08.25 необходимо ли вывести характер заболевания в реестр
Function need_reestr_c_zab_2025( is_oncology, lUSL_OK, osn_diag )

  Local fl := .f.

  If lUSL_OK < 4
    If lUSL_OK == 3 .and. !( Left( osn_diag, 1 ) == 'Z' )
      fl := .t. // условия оказания <амбулаторно> (USL_OK=3) и основной диагноз не из группы Z00-Z99
    Elseif is_oncology == 2
      fl := .t. // при установленном ЗНО
    Endif
  Endif

  Return fl
