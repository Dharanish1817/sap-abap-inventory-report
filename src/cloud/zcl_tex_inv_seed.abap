CLASS zcl_tex_inv_seed DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_tex_inv_seed IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    " Demo data only: modifies the four named rows, not unrelated records.
    DATA rows TYPE STANDARD TABLE OF ztex_inv_stock WITH EMPTY KEY.
    rows = VALUE #(
      ( client = sy-mandt material = 'FABRIC-COTTON' warehouse = 'W001'
        description = 'Cotton fabric' unit = 'KG' stock = '120.000'
        reorder = '200.000' unit_cost = '250.00' currency = 'INR' )
      ( client = sy-mandt material = 'FABRIC-COTTON' warehouse = 'W002'
        description = 'Cotton fabric' unit = 'KG' stock = '300.000'
        reorder = '200.000' unit_cost = '250.00' currency = 'INR' )
      ( client = sy-mandt material = 'THREAD' warehouse = 'W001'
        description = 'Sewing thread' unit = 'M' stock = '1000.000'
        reorder = '500.000' unit_cost = '0.10' currency = 'INR' )
      ( client = sy-mandt material = 'TSHIRT' warehouse = 'W001'
        description = 'Finished T-shirt' unit = 'PC' stock = '45.000'
        reorder = '50.000' unit_cost = '180.00' currency = 'INR' ) ).
    MODIFY ztex_inv_stock FROM TABLE @rows.
    DATA(count) = sy-dbcnt.
    COMMIT WORK.
    out->write( |Synthetic stock rows upserted: { count }| ).
  ENDMETHOD.
ENDCLASS.
