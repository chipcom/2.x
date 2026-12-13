#include 'function.ch'
#include 'inkey.ch'
#include 'chip_color.ch'

// 13.12.26 вывод статусной строки (последняя строка, красный цвет)
FUNCTION stat_msg( s, fl )
  LOCAL tmp_color := SETCOLOR()

  DEFAULT fl TO .t. // "разворачивающаяся" строка
//  if type('cColorSt2Msg') != 'C'
//    Public cColorSt2Msg := cColorStMsg
//  endif
  SETCOLOR( CCOLORSTMSG )
  if len(s) > maxcol() + 1
    s := left( s, maxcol() + 1 )
  endif
  if fl
    @ maxrow(), 0
    str_center( maxrow(), alltrim( s ) )
  else
    @ maxrow(), 0 say padc( s, maxcol() + 1 )
  endif
  @ 2,0 say ''
  SETCOLOR( tmp_color )
  SETCURSOR( 0 )
  RETURN NIL

// 13.12.26 вывод сообщения об ожидании
FUNCTION MyWait( s )

  DEFAULT s TO 'Подождите, работаю ...'
  if len( s ) > maxcol() + 1
    s := left( s, maxcol() + 1 )
  endif
  @ maxrow(), 0 say padc( s, maxcol() + 1 ) color CCOLORWAIT
  @ 2,0 say ''
  RETURN NIL
