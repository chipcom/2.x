#include 'common.ch'
#include 'function.ch'
#include 'chip_mo.ch'

function menu_X_index()

  memvar cmain_menu, main_menu, main_message, first_menu, first_message, func_menu

  AAdd( cmain_menu, 1 )
  AAdd( main_menu, ' ~Переиндексирование ' )
  AAdd( main_message, 'Переиндексирование базы данных' )
  AAdd( first_menu, { '~Переиндексирование' } )
  AAdd( first_message, { ;
    'Переиндексирование базы данных';
  } )
  
  If glob_mo()[ _MO_KOD_TFOMS ] == '103001'
    If !currentuser():isadmin()
      AAdd( func_menu, { 'func_error( 4, "Вход только АДМИНИСТРАТОРУ !" )' } )
    else
      AAdd( func_menu, { 'm_index_DB()' } )
    endif
  else  
    AAdd( func_menu, { 'm_index_DB()' } )
  endif  
  return nil