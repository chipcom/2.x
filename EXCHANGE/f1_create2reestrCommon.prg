// реестры с 2025 года
#include 'common.ch'
#include 'inkey.ch'
#include 'function.ch'
#include 'edit_spr.ch'
#include 'chip_mo.ch'

#define BASE_ISHOD_RZD 500

// 22.12.26 работаем по текущей записи
Function f1_create2reestrCommon( _nyear, p_tip_reestr )

  Local i, j, lst, sVidpoms
  Local locPRVS
  local arr_not_zs, lc, lpods
  Local atmpusl
  Local aDvn_arr_usl
  Local aUslugi
  //

  tarif_zak_sl := human->cena_1

  aUslugi := {}
  atmpusl := {}
  hu->( dbSeek( Str( human->kod, 7 ) ) )  //  find ( Str( human->kod, 7 ) )
  Do While hu->kod == human->kod .and. ! hu->( Eof() )
    lshifr1 := opr_shifr_tfoms( usl->shifr1, usl->kod, human->k_data )
    If is_usluga_tfoms( usl->shifr, lshifr1, human->k_data, , , @lst, , @sVidpoms )
      lshifr := AllTrim( iif( Empty( lshifr1 ), usl->shifr, lshifr1 ) )

      if ( SubStr( lshifr, 1, 2 ) == 'st' ) .or. ( SubStr( lshifr, 1, 2 ) == 'ds' )
        lshifr_KSG := lshifr
        is_KSG := .t.
      endif

      If human_->USL_OK == USL_OK_POLYCLINIC .and. is_usluga_disp_nabl( lshifr )
        ldate_next := c4tod( human->DATE_OPL )
        fl_disp_nabl := .t.
      Endif
      AAdd( atmpusl, lshifr )

      If eq_any( Left( lshifr, 5 ), '1.11.', '55.1.' )
        kol_kd += hu->kol_1
      Elseif Left( lshifr, 5 ) == '2.89.'
        pr_amb_reab := .t.
      Elseif Left( lshifr, 5 ) == '60.9.'
        is_mgi := .t.
      Endif
      locPRVS := put_prvs_to_reestr( human_->PRVS, _NYEAR )

      If human_->USL_OK == USL_OK_POLYCLINIC
        If f_is_neotl_pom( lshifr )
          lfor_pom := 2 // неотложная
        Elseif eq_any( Left( lshifr, 5 ), '60.4.', '60.5.', '60.6.', '60.7.', '60.8.' )
          Select OTD
          dbGoto( human->otd )
          If FieldNum( 'TIP_OTD' ) > 0 .and. otd->TIP_OTD == 1  // отделение приёмного покоя стационара
            lfor_pom := 2 // неотложная
          Endif
        Endif
      Endif
      If lst == 1
        lshifr_zak_sl := lshifr
        If f_is_zak_sl_vr( lshifr ) // зак.случай в п-ке
          is_zak_sl_vr := .t.
        Else
          is_zak_sl_vr := .t. // КСГ
          If human_->USL_OK < 3 .and. p_tip_reestr == TYPE_REESTR_GENERAL
            tarif_zak_sl := hu->STOIM_1
            If !Empty( human_2->pc1 )
              akslp := list2arr( human_2->pc1 )
            Endif
            If !Empty( human_2->pc2 )
              akiro := list2arr( human_2->pc2 )
            Endif
          Endif
          If !Empty( akslp ) .or. !Empty( akiro )
            otd->( dbGoto( human->OTD ) )
            f_put_glob_podr( human_->USL_OK, human->K_DATA ) // заполнить код подразделения
            if isnil( ksl_date )  // это не двойной случай
              tarif_zak_sl := fcena_oms( lshifr, ( human->vzros_reb == 0 ), human->k_data )
            else
              tarif_zak_sl := fcena_oms( lshifr, ( human->vzros_reb == 0 ), ksl_date )
            endif
          Endif
        Endif
      Else
        AAdd( a_usl, hu->( RecNo() ) )
        AAdd( a_usl_name, lshifr )
      Endif
      AAdd( aUslugi, AllTrim( lshifr ) )
    Endif
    hu->( dbSkip() )
  Enddo
  If human_->USL_OK == USL_OK_HOSPITAL .and. human_2->VMP == 1 .and. !emptyany( human_2->VIDVMP, human_2->METVMP ) // ВМП
    is_KSG := .f.
  Endif

  arr_not_zs := PN_usl_replace( human->k_data )
  a_otkaz := {} 
  if is_sluch_dispanser_deti_siroty( human->ishod ) // дисп-ия детей-сирот
    read_arr_dds( human->kod )
  Elseif is_sluch_dispanser_profilaktika_deti( human->ishod ) // профосмотры несовершеннолетних
    arr_usl_otkaz := {}
    read_arr_pn( human->kod )
    If ValType( arr_usl_otkaz ) == 'A'
      For j := 1 To Len( arr_usl_otkaz )
        ar := arr_usl_otkaz[ j ]
        If ValType( ar ) == 'A' .and. Len( ar ) > 9 .and. ValType( ar[ 5 ] ) == 'C' .and. ;
            ValType( ar[ 10 ] ) == 'C' .and. ar[ 10 ] $ 'io'
          lshifr := AllTrim( ar[ 5 ] )
          ldate := human->N_DATA // дата
          If ValType( ar[ 9 ] ) == 'D'
            ldate := ar[ 9 ]
          Endif

          If ar[ 10 ] == 'i' // исследования
            if human->k_data >= 0d20250901
              lc := AScan( arr_not_zs, {| x| x[ 2 ] == lshifr } )
              if lc > 0
                lpods := arr_not_zs[ lc, 1 ]
              else
                lpods := lshifr
              endif
            endif
            If ( i := AScan( np_arr_issled( human->k_data ), {| x| ValType( x[ 1 ] ) == 'C' .and. x[ 1 ] == lpods } ) ) > 0
              AAdd( a_otkaz, { lshifr, ;
                ar[ 6 ], ; // диагноз
                ldate, ; // дата
                correct_profil( ar[ 4 ] ), ; // профиль
                ar[ 2 ], ; // специальность
                0, ;     // цена
                1 } )     // 1-отказ, 2-невозможность
            Endif
          elseIf ar[ 10 ] == 'o' // осмотры
            if human->k_data >= 0d20250901
              lc := AScan( arr_not_zs, {| x| x[ 2 ] == lshifr } )
              if lc > 0
                lpods := arr_not_zs[ lc, 1 ]
              else
                lpods := lshifr
              endif
            else
              If ( i := AScan( np_arr_osmotr_KDP2(), {| x| x[ 1 ] == lshifr } ) ) > 0
                lshifr := np_arr_osmotr_KDP2()[ i, 3 ]  // замена врачебного приёма на 2.3.*
              Endif
            endif
            AAdd( a_otkaz, { lshifr, ;
              ar[ 6 ], ; // диагноз
              ldate, ; // дата
              correct_profil( ar[ 4 ] ), ; // профиль
              ar[ 2 ], ; // специальность
              0, ;     // цена
              1 } )     // 1-отказ, 2-невозможность
          Endif
        Endif
      Next j
    Endif
  elseif is_sluch_dispanser_DVN_prof( human->ishod ) // диспансеризация/профилактика взрослого населения
    is_disp_DVN := .t.
    arr_usl_otkaz := {}
    For i := 1 To 5
      sk := lstr( i )
      pole_diag := 'mdiag' + sk
      pole_1dispans := 'm1dispans' + sk
      pole_dn_dispans := 'mdndispans' + sk
      &pole_diag := Space( 6 )
      &pole_1dispans := 0
      &pole_dn_dispans := CToD( '' )
    Next

    private m1mobilbr := 0
    read_arr_dvn( human->kod )
    aDvn_arr_usl := dvn_arr_usl( human->K_DATA, m1mobilbr )

    If ValType( arr_usl_otkaz ) == 'A' .and. eq_any( human->ishod, 201, 203 ) // не II этап
      For j := 1 To Len( arr_usl_otkaz )
        ar := arr_usl_otkaz[ j ]
        If ValType( ar ) == 'A' .and. Len( ar ) >= 10 .and. ValType( ar[ 5 ] ) == 'C'
          lshifr := AllTrim( ar[ 5 ] )
          // проверим это не переход от ДВН к профилактике по гинекологам
          if eq_any( lshifr, '72.7.19', '72.7.20', '72.7.319', '72.7.320' )
            if ( ii := AScan( arrUslugi_from_dvn_to_pn( human->K_DATA ), ;
               { | x | x[ iif( m1mobilbr == 0, 3, 4 ) ] == lshifr } ) ) > 0
               lshifr := arrUslugi_from_dvn_to_pn( human->K_DATA )[ ii, iif( m1mobilbr == 0, 1, 2 ) ]
            endif
          endif
          If ( i := AScan( aDvn_arr_usl, {| x| iif( ValType( x[ 2 ] ) == 'C', ;
              x[ 2 ] == lshifr, ;
              AScan( x[ 2 ], lshifr ) > 0 ) } ) ) > 0

            If ValType( ar[ 10 ] ) == 'N' .and. Between( ar[ 10 ], 1, 2 )
              AAdd( a_otkaz, { lshifr, ; 
                ar[ 6 ], ; // диагноз
                human->N_DATA, ; // дата
                correct_profil( ar[ 4 ] ), ; // профиль
                ar[ 2 ], ; // специальность
                ar[ 8 ], ; // цена
                ar[ 10 ] } ) // 1-отказ, 2-невозможность
            Endif
          Endif
        Endif
      Next j
    Endif
  Elseif is_sluch_dispanser_COVID( human->ishod ) // углубленная диспансеризация после COVID
    is_disp_DVN_COVID := .t.
    arr_usl_otkaz := {}
    For i := 1 To 5
      sk := lstr( i )
      pole_diag := 'mdiag' + sk
      pole_1dispans := 'm1dispans' + sk
      pole_dn_dispans := 'mdndispans' + sk
      &pole_diag := Space( 6 )
      &pole_1dispans := 0
      &pole_dn_dispans := CToD( '' )
    Next
    read_arr_dvn_covid( human->kod )
    If ValType( arr_usl_otkaz ) == 'A'
      For j := 1 To Len( arr_usl_otkaz )
        ar := arr_usl_otkaz[ j ]
        If ValType( ar ) == 'A' .and. Len( ar ) >= 10 .and. ValType( ar[ 5 ] ) == 'C'
          lshifr := AllTrim( ar[ 5 ] )
          If ( i := AScan( uslugietap_dvn_covid( iif( human->ishod == 401, 1, 2 ) ), {| x| ValType( x[ 2 ] ) == 'C' .and. x[ 2 ] == lshifr } ) ) > 0
          Else   // записываем только федеральные услуги
            If ValType( ar[ 10 ] ) == 'N' .and. Between( ar[ 10 ], 1, 2 )
              AAdd( a_otkaz, { lshifr, ;
                ar[ 6 ], ; // диагноз
                human->N_DATA, ; // дата
                correct_profil( ar[ 4 ] ), ; // профиль
                ar[ 2 ], ; // специальность
                ar[ 8 ], ; // цена
                ar[ 10 ] } ) // 1-отказ, 2-невозможность
            Endif
          Endif
        Endif
      Next j
    Endif
  elseif is_sluch_dispanser_DRZ( human->ishod ) // диспансеризации репродуктивного здоровья
    is_disp_DRZ := .t.
    arr_usl_otkaz := {}
    arr_ne_nazn := {}
    arr_ne_vozm := {}
    For i := 1 To 5
      sk := lstr( i )
      pole_diag := 'mdiag' + sk
      pole_1dispans := 'm1dispans' + sk
      pole_dn_dispans := 'mdndispans' + sk
      &pole_diag := Space( 6 )
      &pole_1dispans := 0
      &pole_dn_dispans := CToD( '' )
    Next
    read_arr_drz( human->kod )
    // не понятно что делать с неназначенными услугами
    If ValType( arr_ne_nazn ) == 'A'
      For j := 1 To Len( arr_ne_nazn )
        ar := arr_ne_nazn[ j ]
        If ValType( ar ) == 'A' .and. Len( ar ) >= 10 .and. ValType( ar[ 5 ] ) == 'C'
          lshifr := AllTrim( ar[ 5 ] )

          If ( i := AScan( uslugietap_drz( iif( human->ishod == BASE_ISHOD_RZD + 1, 1, 2 ), count_years( human->DATE_R, human->k_data ), human->pol, human->k_data ), {| x| ValType( x[ 2 ] ) == 'C' .and. x[ 2 ] == lshifr } ) ) > 0
//            
          Else   // записываем только федеральные услуги
            If ValType( ar[ 10 ] ) == 'N' .and. Between( ar[ 10 ], 1, 2 )
              AAdd( a_otkaz, { lshifr, ;
                ar[ 6 ], ; // диагноз
                human->N_DATA, ; // дата
                correct_profil( ar[ 4 ] ), ; // профиль
                ar[ 2 ], ; // специальность
                ar[ 8 ], ; // цена
                ar[ 10 ] } ) // 1-отказ, 2-невозможность
            Endif
          Endif
        Endif
      Next j
    Endif
    If ValType( arr_ne_vozm ) == 'A'
      For j := 1 To Len( arr_ne_vozm )
        ar := arr_ne_vozm[ j ]
        If ValType( ar ) == 'A' .and. Len( ar ) >= 10 .and. ValType( ar[ 5 ] ) == 'C'
          lshifr := AllTrim( ar[ 5 ] )

          If ( i := AScan( uslugietap_drz( iif( human->ishod == BASE_ISHOD_RZD + 1, 1, 2 ), count_years( human->DATE_R, human->k_data ), human->pol, human->k_data ), {| x| ValType( x[ 2 ] ) == 'C' .and. x[ 2 ] == lshifr } ) ) > 0
//            
          Else   // записываем только федеральные услуги
            If ValType( ar[ 10 ] ) == 'N' .and. Between( ar[ 10 ], 1, 2 )
              AAdd( a_otkaz, { lshifr, ;
                ar[ 6 ], ; // диагноз
                human->N_DATA, ; // дата
                correct_profil( ar[ 4 ] ), ; // профиль
                ar[ 2 ], ; // специальность
                ar[ 8 ], ; // цена
                ar[ 10 ] } ) // 1-отказ, 2-невозможность
            Endif
          Endif
        Endif
      Next j
    Endif
  Endif
  Return aUslugi
