#include 'chip_mo.ch'

// 14.10.25
Function init_public_color()  //   is_create )

//  Local is_local_version := .t.

  Public help_code := -1
//  Public yes_color := .t.
  Public n_list := 1, tek_stroke := 0, fp // для текстовых отчетов
  //

  Public color0, color1, cColorWait, cColorSt2Msg, cColorStMsg, ;
    cCalcMain, cHelpCMain, cColorText, ;
    cHelpCTitle, cHelpCStatus, cDataCScr, cDataCGet, cDataCSay, ;
    cDataCMenu, color13, color14, cColorSt1Msg, cDataPgDn, col_tit_popup, ;
    color5, color8, col1menu := '', col2menu := '', ;
    color_uch, col_tit_uch
  Public p_color_screen := 'W/N*', p_char_screen := ' ' // заполнение экрана
  Public c__cw := 'N+/N' // цвет теней

  color0 := 'N/BG, W+/N'
  color1 := 'W+/B, W+/R'
  color_uch := 'B/BG, W+/B' ; col_tit_uch := 'B+/BG'
  col1menu := color0 + ', B/BG, BG+/N'
  col2menu := color0 + ', B/BG, BG+/N'
  col_tit_popup := 'B/BG'
  //
  cColorStMsg := 'W+/R, , , , B/W'                 // Stat_msg
  cColorSt1Msg := 'W+/R, , , , B/W'                // Stat_msg
  cColorSt2Msg := 'GR+/R, , , , B/W'               // Stat_msg
  cColorWait := 'W+/R*, , , , B/W'                 // Ждите
  //
  cCalcMain := 'N/W, GR+/R'                     // Калькулятор
  //
  cColorText := 'W+/N, BG+/N, , , B/W'
  //
  cHelpCMain := 'W+/RB, W+/N, , , B/W'             // Помощь
  cHelpCTitle := 'G+/RB'
  cHelpCStatus := 'BG+/RB'
  // Ввод данных
  cDataCScr  := 'W+/B, B/BG'
  cDataCGet  := 'W+/B, W+/R, , , BG+/B'
  cDataCSay  := 'BG+/B, W+/R, , , BG+/B'
  cDataCMenu := 'N/BG, W+/N, , , B/W'
  cDataPgDn  := 'BG/B'
  color5     := 'N/W, GR+/R, , , B/W'
  color8     := 'GR+/B, W+/R'
  color13    := 'W/B, W+/R, , , BG+/B'             // некотоpое выделение
  color14    := 'G+/B, W+/R'
  //
/*
  dir_server := read_server_mem( @is_local_version )
  p_name_comp := iif( is_local_version, '', AllTrim( NetName() ) + hb_ps() + hb_UserName() )

  if ! checking_access_to_server( dir_server() )
    app_finish()
  endif

  If !is_create .and. !hb_FileExists( dir_server() + 'human' + sdbf() )
    func_error( 'Не обнаружены файлы базы данных! Обратитесь к системному администратору.' )
    app_finish()
  Endif
  //
  If hb_FileExists( dir_server() + 'plat.dbf' )
    func_error( 'Вероятнее всего, Вы запускаете программу в каталоге СЧЕТА. Это недопустимо!' )
    app_finish()
  Endif
//  Public flag_chip := .f.
//  Delete file ttt.ttt
  hb_vfErase( cur_dir() + 'ttt.ttt' )
  Return is_local_version
*/
  return nil
