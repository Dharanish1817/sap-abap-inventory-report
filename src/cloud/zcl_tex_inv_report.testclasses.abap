" Paste in Local Test Classes of ZCL_TEX_INV_REPORT in Eclipse ADT.
CLASS ltc_inventory DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS low_stock FOR TESTING.
    METHODS threshold_boundary FOR TESTING.
    METHODS zero_stock FOR TESTING.
    METHODS decimal_valuation FOR TESTING.
ENDCLASS.
CLASS ltc_inventory IMPLEMENTATION.
  METHOD low_stock.
    DATA(r) = zcl_tex_inv_report=>evaluate( iv_stock = '120.000' iv_reorder = '200.000' iv_cost = '250.00' ).
    cl_abap_unit_assert=>assert_equals( act = r-stock_status exp = 'LOW STOCK' ).
    cl_abap_unit_assert=>assert_equals( act = r-inventory_value exp = CONV zcl_tex_inv_report=>ty_value( '30000.00' ) ).
  ENDMETHOD.
  METHOD threshold_boundary.
    DATA(r) = zcl_tex_inv_report=>evaluate( iv_stock = '50.000' iv_reorder = '50.000' iv_cost = '180.00' ).
    cl_abap_unit_assert=>assert_equals( act = r-stock_status exp = 'OK' ).
  ENDMETHOD.
  METHOD zero_stock.
    DATA(r) = zcl_tex_inv_report=>evaluate( iv_stock = 0 iv_reorder = 50 iv_cost = 180 ).
    cl_abap_unit_assert=>assert_equals( act = r-stock_status exp = 'LOW STOCK' ).
    cl_abap_unit_assert=>assert_initial( act = r-inventory_value ).
  ENDMETHOD.
  METHOD decimal_valuation.
    DATA(r) = zcl_tex_inv_report=>evaluate( iv_stock = '1.250' iv_reorder = '1.000' iv_cost = '2.40' ).
    cl_abap_unit_assert=>assert_equals( act = r-inventory_value exp = CONV zcl_tex_inv_report=>ty_value( '3.00' ) ).
  ENDMETHOD.
ENDCLASS.
