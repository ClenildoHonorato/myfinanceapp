import 'package:intl/intl.dart';

class AppFormatters {
  AppFormatters._();

  static final NumberFormat currency = NumberFormat.simpleCurrency(
    locale: 'pt_BR',
  );

  static final DateFormat shortDate = DateFormat('dd/MM/yyyy', 'pt_BR');

  static final DateFormat monthYear = DateFormat('MMM/yyyy', 'pt_BR');
}
