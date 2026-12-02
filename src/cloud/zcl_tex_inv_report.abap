CLASS zcl_tex_inv_report DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    TYPES ty_material TYPE c LENGTH 18.
    TYPES ty_warehouse TYPE c LENGTH 4.
    TYPES ty_qty TYPE p LENGTH 9 DECIMALS 3.
    TYPES ty_cost TYPE p LENGTH 9 DECIMALS 2.
    TYPES ty_value TYPE p LENGTH 16 DECIMALS 2.
    TYPES: BEGIN OF ty_result,
             material TYPE ty_material,
             warehouse TYPE ty_warehouse,
             description TYPE c LENGTH 60,
             unit TYPE c LENGTH 3,
             stock TYPE ty_qty,
             reorder TYPE ty_qty,
             unit_cost TYPE ty_cost,
             currency TYPE c LENGTH 5,
             inventory_value TYPE ty_value,
             stock_status TYPE c LENGTH 12,
           END OF ty_result.
    TYPES ty_results TYPE STANDARD TABLE OF ty_result WITH EMPTY KEY.
    CLASS-METHODS evaluate
      IMPORTING iv_stock TYPE ty_qty iv_reorder TYPE ty_qty iv_cost TYPE ty_cost
      RETURNING VALUE(rs_result) TYPE ty_result.
    CLASS-METHODS get_inventory
      IMPORTING iv_material TYPE ty_material OPTIONAL
                iv_warehouse TYPE ty_warehouse OPTIONAL
                iv_low_only TYPE abap_bool DEFAULT abap_false
      RETURNING VALUE(rt_result) TYPE ty_results.
ENDCLASS.

CLASS zcl_tex_inv_report IMPLEMENTATION.
  METHOD evaluate.
    rs_result-stock = iv_stock.
    rs_result-reorder = iv_reorder.
    rs_result-unit_cost = iv_cost.
    rs_result-inventory_value = CONV ty_value( iv_stock * iv_cost ).
    rs_result-stock_status = COND #( WHEN iv_stock < iv_reorder THEN 'LOW STOCK'
                                    ELSE 'OK' ).
  ENDMETHOD.

  METHOD get_inventory.
    DATA material_filter TYPE RANGE OF ty_material.
    DATA warehouse_filter TYPE RANGE OF ty_warehouse.
    IF iv_material IS NOT INITIAL.
      material_filter = VALUE #( ( sign = 'I' option = 'EQ' low = iv_material ) ).
    ENDIF.
    IF iv_warehouse IS NOT INITIAL.
      warehouse_filter = VALUE #( ( sign = 'I' option = 'EQ' low = iv_warehouse ) ).
    ENDIF.
    SELECT material, warehouse, description, unit, stock, reorder, unit_cost, currency
      FROM ztex_inv_stock
      WHERE material IN @material_filter AND warehouse IN @warehouse_filter
      ORDER BY material, warehouse
      INTO TABLE @DATA(stock_rows).
    LOOP AT stock_rows INTO DATA(stock_row).
      DATA(result) = evaluate( iv_stock = CONV #( stock_row-stock )
                               iv_reorder = CONV #( stock_row-reorder )
                               iv_cost = CONV #( stock_row-unit_cost ) ).
      IF iv_low_only = abap_true AND result-stock_status <> 'LOW STOCK'.
        CONTINUE.
      ENDIF.
      result-material = stock_row-material.
      result-warehouse = stock_row-warehouse.
      result-description = stock_row-description.
      result-unit = stock_row-unit.
      result-currency = stock_row-currency.
      APPEND result TO rt_result.
    ENDLOOP.
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    " Change these three values in ADT for a filtered console run.
    DATA material TYPE ty_material.
    DATA warehouse TYPE ty_warehouse.
    DATA low_only TYPE abap_bool VALUE abap_false.
    DATA(results) = get_inventory( iv_material = material
                                   iv_warehouse = warehouse
                                   iv_low_only = low_only ).
    out->write( 'Textile inventory report | synthetic demo' ).
    out->write( |Rows: { lines( results ) }| ).
    out->write( results ).
    " Values are per row/currency; never add different currencies together.
  ENDMETHOD.
ENDCLASS.
