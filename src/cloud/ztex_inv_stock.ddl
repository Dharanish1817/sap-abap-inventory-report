@EndUserText.label : 'Demo textile inventory stock'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table ztex_inv_stock {
  key client   : abap.clnt not null;
  key material : abap.char(18) not null;
  key warehouse : abap.char(4) not null;
  description : abap.char(60);
  unit         : abap.char(3);
  stock        : abap.dec(13,3);
  reorder      : abap.dec(13,3);
  unit_cost    : abap.dec(13,2);
  currency     : abap.cuky;
}
