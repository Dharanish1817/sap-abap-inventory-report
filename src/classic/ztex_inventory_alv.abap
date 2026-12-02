" Optional STANDARD ABAP variant; NOT for strict ABAP Cloud or a BTP-only system.
" Run only in an authorized development/sandbox client. No table updates.
REPORT ztex_inventory_alv.
PARAMETERS p_werks TYPE mard-werks OBLIGATORY.
DATA gv_matnr TYPE mara-matnr.
SELECT-OPTIONS s_matnr FOR gv_matnr.
PARAMETERS p_lgort TYPE mard-lgort OBLIGATORY.
PARAMETERS p_min TYPE p LENGTH 9 DECIMALS 3 DEFAULT '50.000'.
PARAMETERS p_low AS CHECKBOX DEFAULT abap_false.

TYPES: BEGIN OF ty_row,
         matnr TYPE mara-matnr,
         werks TYPE mard-werks,
         lgort TYPE mard-lgort,
         meins TYPE mara-meins,
         labst TYPE mard-labst,
         vprsv TYPE mbew-vprsv,
         stprs TYPE mbew-stprs,
         verpr TYPE mbew-verpr,
         peinh TYPE mbew-peinh,
         waers TYPE t001-waers,
         inventory_value TYPE p LENGTH 16 DECIMALS 2,
         stock_status TYPE c LENGTH 12,
         valuation_status TYPE c LENGTH 24,
       END OF ty_row.
DATA gt_rows TYPE STANDARD TABLE OF ty_row WITH EMPTY KEY.

START-OF-SELECTION.
  IF p_min < 0.
    MESSAGE 'Reorder threshold must be non-negative' TYPE 'E'.
  ENDIF.
  " Restrict the demo to a single plant/storage location. These checks are
  " illustrative; customer security must review the authorization concept.
  AUTHORITY-CHECK OBJECT 'M_MATE_WRK' ID 'ACTVT' FIELD '03' ID 'WERKS' FIELD p_werks.
  IF sy-subrc <> 0.
    MESSAGE 'Plant display authorization required' TYPE 'E'.
  ENDIF.
  AUTHORITY-CHECK OBJECT 'M_MSEG_LGO' ID 'ACTVT' FIELD '03' ID 'WERKS' FIELD p_werks ID 'LGORT' FIELD p_lgort.
  IF sy-subrc <> 0.
    MESSAGE 'Storage location display authorization required' TYPE 'E'.
  ENDIF.
  " Read unrestricted-use stock only. Ignore split-valuated subrecords.
  SELECT a~matnr, d~werks, d~lgort, a~meins, d~labst,
         v~vprsv, v~stprs, v~verpr, v~peinh, c~waers
    FROM mara AS a
    INNER JOIN mard AS d ON d~matnr = a~matnr
    INNER JOIN t001w AS w ON w~werks = d~werks
    LEFT OUTER JOIN mbew AS v ON v~matnr = d~matnr AND v~bwkey = w~bwkey AND v~bwtar = @space
    LEFT OUTER JOIN t001k AS k ON k~bwkey = w~bwkey
    LEFT OUTER JOIN t001 AS c ON c~bukrs = k~bukrs
    WHERE d~werks = @p_werks AND d~lgort = @p_lgort AND a~matnr IN @s_matnr
    INTO CORRESPONDING FIELDS OF TABLE @gt_rows.
  LOOP AT gt_rows ASSIGNING FIELD-SYMBOL(<row>).
    <row>-stock_status = COND #( WHEN <row>-labst < p_min THEN 'LOW STOCK' ELSE 'OK' ).
    IF <row>-peinh > 0 AND ( <row>-vprsv = 'S' OR <row>-vprsv = 'V' ).
      DATA(price) = COND mbew-stprs( WHEN <row>-vprsv = 'S' THEN <row>-stprs ELSE <row>-verpr ).
      <row>-inventory_value = <row>-labst * price / <row>-peinh.
      <row>-valuation_status = 'ESTIMATE'.
    ELSE.
      <row>-valuation_status = 'PRICE UNAVAILABLE'.
    ENDIF.
  ENDLOOP.
  IF p_low = abap_true.
    DELETE gt_rows WHERE stock_status <> 'LOW STOCK'.
  ENDIF.
  IF gt_rows IS INITIAL.
    MESSAGE 'No inventory rows matched' TYPE 'S'.
    RETURN.
  ENDIF.
  TRY.
      cl_salv_table=>factory( IMPORTING r_salv_table = DATA(alv) CHANGING t_table = gt_rows ).
      alv->get_columns( )->set_optimize( abap_true ).
      alv->display( ).
    CATCH cx_salv_msg INTO DATA(err).
      DATA(message) = err->get_text( ).
      MESSAGE message TYPE 'I'.
  ENDTRY.
