/*
SELECT M.id, M.id_method, METH.method, M.id_name, M.i_group, M.id_model, M.date_begin, M.date_end FROM m005 AS M, method_VMP AS METH
WHERE M.id_method = METH.id;
*/
SELECT idhm, hmname, diag, hvid, hgr, hmodp, idmodp, datebeg, dateend FROM v019;
