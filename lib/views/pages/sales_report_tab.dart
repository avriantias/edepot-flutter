import 'package:animated_snack_bar/animated_snack_bar.dart';
import 'package:edepot/models/transaction_depot_model.dart';
import 'package:edepot/shared/theme.dart';
import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';

class SalesReportTab extends StatefulWidget {
  final List<TransactionDepot> transactions;
  const SalesReportTab({super.key, required this.transactions});
  @override
  // ignore: library_private_types_in_public_api
  _SalesReportTabState createState() => _SalesReportTabState();
}

class _SalesReportTabState extends State<SalesReportTab> {
  DateTime? startDate;
  DateTime? endDate;
  List<SalesReport> reports = [];

  @override
  void initState() {
    super.initState();
    _generateReport();
  }

  void _generateReport() {
    List<TransactionDepot> allTransactions = widget.transactions;

    // 🔥 Filter tanggal hanya jika startDate & endDate tidak null
    if (startDate != null && endDate != null) {
      allTransactions = allTransactions.where((trx) {
        final trxDate = DateTime.parse(trx.createdAt.toString());
        return trxDate.isAfter(startDate!.subtract(const Duration(days: 1))) &&
            trxDate.isBefore(endDate!.add(const Duration(days: 1)));
      }).toList();
    }

    List<SalesReport> result = generateSalesReport(allTransactions);
    setState(() {
      reports = result;
    });
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024, 1),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        startDate = picked.start;
        endDate = picked.end;
      });
      _generateReport();
    }
  }

  @override
  Widget build(BuildContext context) {
    double totalIncome =
        reports.fold(0, (sum, r) => sum + r.totalIncome); // ✅ Total footer

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            GestureDetector(
              onTap: _pickDateRange,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: blueColor,
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Pilih Tanggal',
                  style: blueTextStyle.copyWith(
                    fontSize: 12,
                    fontWeight: bold,
                  ),
                ),
              ),
            ),
            const SizedBox(
              width: 10,
            ),
            GestureDetector(
              onTap: () async {
                await generatePdf(reports);
                AnimatedSnackBar.material(
                  'PDF Berhasil Disimpan!',
                  type: AnimatedSnackBarType.success,
                  // ignore: use_build_context_synchronously
                ).show(context);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: blueColor,
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Download PDF',
                  style: blueTextStyle.copyWith(
                    fontSize: 12,
                    fontWeight: bold,
                  ),
                ),
              ),
            )
          ],
        ),
        if (startDate != null && endDate != null)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              "Periode: ${DateFormat('dd/MM/yyyy').format(startDate!)} - ${DateFormat('dd/MM/yyyy').format(endDate!)}",
              style: blackTextStyle.copyWith(
                fontSize: 10,
                fontWeight: bold,
              ),
            ),
          ),
        Expanded(
          child: reports.isEmpty
              ? Center(
                  child: Text(
                    "Tidak ada data penjualan",
                    style: blackTextStyle.copyWith(
                      fontSize: 12,
                      fontWeight: bold,
                    ),
                  ),
                )
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: [
                      DataColumn(
                          label: Text(
                        "No",
                        style: blackTextStyle.copyWith(
                          fontSize: 12,
                          fontWeight: bold,
                        ),
                      )),
                      DataColumn(
                          label: Text(
                        "Produk",
                        style: blackTextStyle.copyWith(
                          fontSize: 12,
                          fontWeight: bold,
                        ),
                      )),
                      DataColumn(
                          label: Text(
                        "Harga Satuan",
                        style: blackTextStyle.copyWith(
                          fontSize: 12,
                          fontWeight: bold,
                        ),
                      )),
                      DataColumn(
                          label: Text(
                        "Qty Terjual",
                        style: blackTextStyle.copyWith(
                          fontSize: 12,
                          fontWeight: bold,
                        ),
                      )),
                      DataColumn(
                          label: Text(
                        "Total",
                        style: blackTextStyle.copyWith(
                          fontSize: 12,
                          fontWeight: bold,
                        ),
                      )),
                    ],
                    rows: List.generate(reports.length, (index) {
                      final r = reports[index];
                      return DataRow(cells: [
                        DataCell(Text(
                          (index + 1).toString(),
                          style: blackTextStyle.copyWith(
                            fontSize: 12,
                          ),
                        )),
                        DataCell(Text(
                          r.productName,
                          style: blackTextStyle.copyWith(
                            fontSize: 12,
                          ),
                        )),
                        DataCell(Text(
                          "Rp ${r.unitPrice.toStringAsFixed(0)}",
                          style: blackTextStyle.copyWith(
                            fontSize: 12,
                          ),
                        )),
                        DataCell(Text(
                          r.totalQuantity.toString(),
                          style: blackTextStyle.copyWith(
                            fontSize: 12,
                          ),
                        )),
                        DataCell(Text(
                          "Rp ${r.totalIncome.toStringAsFixed(0)}",
                          style: blackTextStyle.copyWith(
                            fontSize: 12,
                          ),
                        )),
                      ]);
                    }),
                  ),
                ),
        ),
        if (reports.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.grey.shade200,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  "Total Income: Rp ${totalIncome.toStringAsFixed(0)}",
                  style: blackTextStyle.copyWith(
                    fontSize: 13,
                    fontWeight: bold,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class SalesReport {
  final String productName;
  final int totalQuantity;
  final double totalIncome;
  final double unitPrice;

  SalesReport({
    required this.productName,
    required this.totalQuantity,
    required this.totalIncome,
    required this.unitPrice,
  });
}

List<SalesReport> generateSalesReport(List<TransactionDepot> transactions) {
  Map<String, SalesReport> map = {};
  for (var trx in transactions) {
    for (var detail in trx.transactionDetails) {
      final name = detail.product.name;
      final qty = detail.quantity;
      final price = double.tryParse(detail.product.price.toString()) ?? 0.0;
      final total = price * qty;
      final unitPrice = qty > 0 ? price : 0.0; // harga satuan tetap sama

      if (!map.containsKey(name)) {
        map[name] = SalesReport(
            productName: name,
            totalQuantity: qty,
            totalIncome: total,
            unitPrice: unitPrice);
      } else {
        final existing = map[name]!;
        map[name] = SalesReport(
          productName: name,
          totalQuantity: existing.totalQuantity + qty,
          totalIncome: existing.totalIncome + total,
          unitPrice: unitPrice,
        );
      }
    }
  }
  return map.values.toList();
}

Future<void> generatePdf(List<SalesReport> reports) async {
  final pdf = pw.Document();
  final currencyFormatter = NumberFormat.currency(locale: 'id', symbol: 'Rp ');

  double grandTotal = reports.fold(0, (sum, r) => sum + r.totalIncome);

  pdf.addPage(
    pw.Page(
      build: (pw.Context context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text("Laporan Penjualan",
                style:
                    pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            // ignore: deprecated_member_use
            pw.Table.fromTextArray(
              headers: ['No', 'Produk', 'Harga Satuan', 'Qty', 'Total'],
              data: List.generate(reports.length, (i) {
                final r = reports[i];
                return [
                  (i + 1).toString(),
                  r.productName,
                  currencyFormatter.format(r.unitPrice),
                  r.totalQuantity.toString(),
                  currencyFormatter.format(r.totalIncome),
                ];
              }),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              border: pw.TableBorder.all(width: 1),
              cellAlignment: pw.Alignment.centerLeft,
            ),
            pw.SizedBox(height: 20),
            pw.Text("Total Income: ${currencyFormatter.format(grandTotal)}",
                style:
                    pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          ],
        );
      },
    ),
  );

  final dir = await getExternalStorageDirectory();
  final file = File("${dir!.path}/laporan-penjualan.pdf");
  await file.writeAsBytes(await pdf.save());
}
