import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../features/orders/domain/order_model.dart';

class PdfGenerator {
  static final _currencyFormat =
      NumberFormat.currency(locale: 'en_IN', symbol: '₹');

  /// Generate and share/print an order invoice PDF
  static Future<void> generateInvoice(OrderModel order) async {
    final pdf = pw.Document();
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Sri Venkateswara Nursery',
                        style: pw.TextStyle(
                          fontSize: 22,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.green800,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'Grow Your World',
                        style: const pw.TextStyle(
                          fontSize: 12,
                          color: PdfColors.grey600,
                        ),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'INVOICE',
                        style: pw.TextStyle(
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.green800,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text('Order #${order.id.substring(0, 8).toUpperCase()}'),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Divider(color: PdfColors.green800, thickness: 2),
              pw.SizedBox(height: 20),

              // Customer & order info
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Bill To:',
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      pw.Text(order.customerName),
                      pw.Text(order.customerPhone),
                      pw.Text(order.address.fullAddress),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('Date: ${dateFormat.format(order.createdAt)}'),
                      pw.Text('Status: ${order.status}'),
                      pw.Text('Payment: ${order.paymentMethod}'),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 24),

              // Items table
              pw.TableHelper.fromTextArray(
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColors.green800,
                ),
                cellPadding:
                    const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                headers: ['#', 'Item', 'Qty', 'Price', 'Total'],
                data: order.items.asMap().entries.map((entry) {
                  final i = entry.key;
                  final item = entry.value;
                  return [
                    '${i + 1}',
                    item.name,
                    '${item.quantity}',
                    _currencyFormat.format(item.price),
                    _currencyFormat.format(item.total),
                  ];
                }).toList(),
              ),
              pw.SizedBox(height: 16),

              // Totals
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Container(
                  width: 200,
                  child: pw.Column(
                    children: [
                      _buildTotalRow('Subtotal', order.subtotal),
                      if (order.deliveryCharge > 0)
                        _buildTotalRow('Delivery', order.deliveryCharge),
                      if (order.discount > 0)
                        _buildTotalRow('Discount', -order.discount),
                      pw.Divider(),
                      _buildTotalRow('Total', order.total, bold: true),
                    ],
                  ),
                ),
              ),
              pw.SizedBox(height: 32),

              // Footer
              pw.Divider(color: PdfColors.grey400),
              pw.SizedBox(height: 8),
              pw.Center(
                child: pw.Text(
                  'Thank you for shopping with Sri Venkateswara Nursery!',
                  style: const pw.TextStyle(
                    color: PdfColors.grey600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'SVN_Invoice_${order.id.substring(0, 8)}.pdf',
    );
  }

  static pw.Widget _buildTotalRow(String label, double amount,
      {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label,
              style: bold
                  ? pw.TextStyle(fontWeight: pw.FontWeight.bold)
                  : null),
          pw.Text(_currencyFormat.format(amount),
              style: bold
                  ? pw.TextStyle(fontWeight: pw.FontWeight.bold)
                  : null),
        ],
      ),
    );
  }
}
