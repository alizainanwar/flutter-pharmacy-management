import 'package:web/web.dart' as web;

/// Opens the browser print dialog on web platforms.
void printInvoicePage() {
  web.window.print();
}
