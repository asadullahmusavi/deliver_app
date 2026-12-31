import 'package:delivery_portal/features/new_shipment/data/excel_classifier.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  void matches(Map<String, String> examples) {
    for (final entry in examples.entries) {
      expect(predictExcelField(entry.key), entry.value, reason: entry.key);
    }
  }

  test('keeps English and Arabic headers from existing files working', () {
    matches({
      'recipient_name': 'name',
      'CUSTOMER_NAME': 'name',
      'اسم المستلم': 'name',
      'phone_number': 'phone',
      'recipient_phone': 'phone',
      'رقم الجوال': 'phone',
      'delivery_address': 'address',
      'عنوان التوصيل': 'address',
      'description': 'contents',
      'Shipment Description': 'contents',
      'محتويات الشحنة': 'contents',
      'lat': 'latitude',
      'Lng': 'longitude',
      'lon': 'longitude',
      'خط العرض': 'latitude',
      'خط الطول': 'longitude',
      'cod': 'cod_omr',
      'cod_amount': 'cod_omr',
      'cod_amount_omr': 'cod_omr',
      'مبلغ التحصيل بالريال العماني': 'cod_omr',
      'service_type': 'service',
      'نوع الخدمة': 'service',
      'delivery_company_id': 'carrier_id',
      'رقم شركة التوصيل': 'carrier_id',
      'branch_id': 'branch_id',
      'رقم الفرع': 'branch_id',
    });
  });

  test('recognizes merchant exports and separate name and street fields', () {
    matches({
      'Shipping Name': 'name',
      'Shipping First Name': 'first_name',
      'Shipping Last Name': 'last_name',
      'Shipping Phone': 'phone',
      'Shipping Address1': 'address',
      'Shipping Address2': 'address2',
      'Shipping City': 'city',
      'Shipping District': 'area',
      'Lineitem name': 'contents',
      'Product Name': 'contents',
      'phone (+968)': 'phone',
      'GSM No.': 'phone',
      'COD (OMR)': 'cod_omr',
      'C.O.D.': 'cod_omr',
      'Customer’s Name': 'name',
      'ShipToName': 'name',
      'deliveryAddress': 'address',
      'GPS_Latitude': 'latitude',
      'GPS Longitude': 'longitude',
    });
  });

  test('recognizes Arabic variants and matching bilingual labels', () {
    matches({
      'أسم المُسْتَلِم': 'name',
      'رقم هـاتف العميـل': 'phone',
      'الولاية': 'city',
      'منطقة التوصيل': 'area',
      'العنوان بالتفصيل': 'address',
      'العنوان ٢': 'address2',
      'مبلغ التحصيل ر.ع.': 'cod_omr',
      'اسم المنتج': 'contents',
      'اسم العميل / Customer name': 'name',
      'العنوان\nAddress': 'address',
      'Phone | رقم الجوال': 'phone',
    });
  });

  test('predicts unseen headings with small spelling errors', () {
    matches({
      'Custmer Name': 'name',
      'Reciever Phone': 'phone',
      'Shiping Adress 1': 'address',
      'Prodcut name': 'contents',
      'رقم هاتف المستمل': 'phone',
      'عنوان العمبل': 'address',
    });
  });

  test('merchant exports preserve destination details and product quantities',
      () {
    matches({
      'shipping_address_first_name': 'first_name',
      'shipping_address_last_name': 'last_name',
      'Consignee Mobile': 'phone',
      'Customer Contact Number': 'phone',
      'رقم تواصل المستلم': 'phone',
      'الاسم الأول للمستلم': 'first_name',
      'shippingAddressCity': 'city',
      'Shipping Province': 'governorate',
      'Region': 'governorate',
      'محافظة التوصيل': 'governorate',
      'اسم الحي': 'area',
      'Location': 'address',
      'الموقع': 'address',
      'اسم الشارع': 'address',
      'أقرب معلم': 'address2',
      'Parcel Details': 'contents',
      'Lineitem quantity': 'quantity',
      'Qty.': 'quantity',
      'كمية المنتج': 'quantity',
      'رقم الشقة': 'address2',
      'إحداثيات الموقع': 'coordinates',
      'GPSCoordinates': 'coordinates',
      'Latitude / Longitude': 'coordinates',
      'Lat, Lng': 'coordinates',
      'Google Maps Link': 'coordinates',
      'رابط الموقع': 'coordinates',
      'تعليمات التوصيل': 'delivery_notes',
      'Driver Notes': 'delivery_notes',
    });
  });

  test('Arabic and English names on one heading must agree', () {
    matches({
      'الاسم (Customer Name)': 'name',
      'اسم المنتج Product Name': 'contents',
      'Shipping City - الولاية': 'city',
      'Governorate [المحافظة]': 'governorate',
      'Recipient phone — رقم الهاتف': 'phone',
      'الكمية / Qty': 'quantity',
    });
    for (final label in [
      'Phone (اسم المستلم)',
      'الاسم Shipping City',
      'Sender Name / اسم المستلم',
      'COD (Price)',
      'COD / المبلغ',
      'Delivery Notes | Internal Note',
    ]) {
      expect(predictExcelField(label), isNull, reason: label);
    }
  });

  test('explicit sender contacts stay separate from recipient details', () {
    matches({
      'Sender Mobile': 'pickup_phone',
      'Sender Name': 'pickup_name',
      'Sender address': 'pickup_address',
      'pickup_contact_number': 'pickup_phone',
      'Pick up address': 'pickup_address',
      'اسم المرسل': 'pickup_name',
      'اسم المرسل إليه': 'name',
      'عنوان المرسل إليه': 'address',
      'رقم هاتف المرسل إليه': 'phone',
      'رقم هاتف المرسل': 'pickup_phone',
      'رقم هاتف المستلم': 'phone',
      'موقع المرسل': 'pickup_address',
      'موقع المستلم': 'address',
    });
  });

  test('does not guess money, service, map pins or IDs', () {
    for (final label in [
      'Order Total',
      'Cash',
      'Amount',
      'Price (OMR)',
      'Delivery fees',
      'COD (AED)',
      'COD USD',
      r'COD ($)',
      'COD (Baisa)',
      'COD %',
      'COD Status',
      'COD amout OMR',
      'Shipping Method',
      'Servcie',
      'Delivry Company ID',
      'Brnch ID',
      'Latitdue',
      'Longitide',
      'GPS Cooridnates',
      'Sender Map Link',
      'Pickup Latitude',
      'Delivery charge',
      'Shipping cost',
      'Units Price',
      'Parcel Quantity',
      'عدد الشحنات',
      'Shipment Count',
      'الإجمالي',
      'سعر التوصيل',
      'المبلغ',
      'مبلغ التحصيل بالدرهم',
    ]) {
      expect(predictExcelField(label), isNull, reason: label);
    }
  });

  test('rejects other contacts, unrelated fields and ambiguous labels', () {
    for (final label in [
      '',
      'Customer ID',
      'Customer Note',
      'Order Number',
      'Order Name',
      'Lineitem price',
      'Item SKU',
      'Phone 2',
      'Address 3',
      'Billing Address',
      'Billing Name',
      'Billing Phone',
      'Shipper Name',
      'Sender Number',
      'Warehouse Name',
      'Pickup Branch',
      'Collection phone',
      'Billing Region',
      'Invoice Address',
      'Customer Notes',
      'Private Notes',
      'ملاحظات',
      'اسم المتجر',
      'رقم هاتف المستودع',
      'هاتف العامل',
      'رقم الناقل',
      'رقم المندوب',
      'رقم الطلب',
      'الاسم / Mobile',
      'Phone | Unknown',
      'name' * 100,
    ]) {
      expect(predictExcelField(label), isNull, reason: label);
    }
  });
}
