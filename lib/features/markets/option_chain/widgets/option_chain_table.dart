
import 'package:flutter/material.dart';
import '../models/option_chain_model.dart';

class OptionChainTable extends StatelessWidget {
  final OptionChainModel optionChain;

  const OptionChainTable({
    super.key,
    required this.optionChain,
  });

  static const double columnWidth = 78;
  static const double strikeWidth = 90;

  int get atmStrike => optionChain.atmStrike;

  @override
  Widget build(BuildContext context) {
    const callHeaders = [
      'OI', 'Chng OI', 'Volume', 'IV', 'LTP',
      'Chng', 'Bid Qty', 'Bid', 'Ask', 'Ask Qty',
    ];

    const putHeaders = [
      'Bid Qty', 'Bid', 'Ask', 'Ask Qty', 'Chng',
      'LTP', 'IV', 'Volume', 'Chng OI', 'OI',
    ];

    final tableWidth = columnWidth * 20 + strikeWidth;

    return Column(
      children: [
        _buildLegend(),

        Expanded(
          child: Scrollbar(
            thumbVisibility: true,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: tableWidth,
                child: Column(
                  children: [
                    _buildGroupHeader(),

                    _buildColumnHeader(
                      callHeaders,
                      putHeaders,
                    ),

                    Expanded(
                      child: ListView.builder(
                        itemCount: optionChain.entries.length,
                        itemBuilder: (context, index) {
                          return _buildRow(
                            optionChain.entries[index],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGroupHeader() {
    return Row(
      children: [
        _groupCell(
          'CALLS',
          columnWidth * 10,
          Colors.green.shade800,
        ),
        _groupCell(
          'STRIKE',
          strikeWidth,
          Colors.blueGrey.shade900,
        ),
        _groupCell(
          'PUTS',
          columnWidth * 10,
          Colors.red.shade800,
        ),
      ],
    );
  }

  Widget _groupCell(
      String title,
      double width,
      Color color,
      ) {
    return Container(
      width: width,
      height: 35,
      alignment: Alignment.center,
      color: color,
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildColumnHeader(
      List<String> calls,
      List<String> puts,
      ) {
    return Container(
      color: Colors.blueGrey.shade700,
      child: Row(
        children: [
          ...calls.map((e) => _headerCell(e)),
          _headerCell('STRIKE', width: strikeWidth),
          ...puts.map((e) => _headerCell(e)),
        ],
      ),
    );
  }

  Widget _headerCell(
      String title, {
        double width = columnWidth,
      }) {
    return Container(
      width: width,
      height: 42,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(2),
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildRow(OptionChainEntry entry) {
    final isATM = entry.strike == atmStrike;

    final callColor = isATM
        ? Colors.deepPurple.withValues(alpha: 0.12)
        : entry.strike < atmStrike
        ? Colors.green.withValues(alpha: 0.12)
        : Colors.orange.withValues(alpha: 0.12);

    final putColor = isATM
        ? Colors.deepPurple.withValues(alpha: 0.12)
        : entry.strike > atmStrike
        ? Colors.red.withValues(alpha: 0.12)
        : Colors.blue.withValues(alpha: 0.12);

    final c = entry.calls;
    final p = entry.puts;

    return Row(
      children: [
        _dataCell(c.oi, callColor),
        _dataCell(c.changeOi, callColor, isChange: true),
        _dataCell(c.volume, callColor),
        _dataCell(c.iv, callColor),
        _dataCell(c.ltp, callColor),
        _dataCell(c.change, callColor, isChange: true),
        _dataCell(c.bidQty, callColor),
        _dataCell(c.bid, callColor),
        _dataCell(c.ask, callColor),
        _dataCell(c.askQty, callColor),

        Container(
          width: strikeWidth,
          height: 45,
          alignment: Alignment.center,
          color: isATM
              ? Colors.deepPurple
              : Colors.blueGrey.withValues(alpha: 0.15),
          child: Text(
            entry.strike.toString(),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isATM ? Colors.white : null,
            ),
          ),
        ),

        _dataCell(p.bidQty, putColor),
        _dataCell(p.bid, putColor),
        _dataCell(p.ask, putColor),
        _dataCell(p.askQty, putColor),
        _dataCell(p.change, putColor, isChange: true),
        _dataCell(p.ltp, putColor),
        _dataCell(p.iv, putColor),
        _dataCell(p.volume, putColor),
        _dataCell(p.changeOi, putColor, isChange: true),
        _dataCell(p.oi, putColor),
      ],
    );
  }

  Widget _dataCell(
      num value,
      Color background, {
        bool isChange = false,
      }) {
    final color = isChange
        ? value > 0
        ? Colors.green.shade700
        : value < 0
        ? Colors.red.shade700
        : null
        : null;

    final display = isChange
        ? '${value > 0 ? '+' : ''}${value.toStringAsFixed(0)}'
        : value % 1 != 0
        ? value.toStringAsFixed(2)
        : value.toStringAsFixed(0);

    return Container(
      width: columnWidth,
      height: 45,
      alignment: Alignment.center,
      color: background,
      child: Text(
        display,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 8,
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 6,
        children: [
          _legendItem('Call ITM', Colors.green.shade100),
          _legendItem('Call OTM', Colors.orange.shade100),
          _legendItem('ATM', Colors.deepPurple.shade200),
          _legendItem('Put ITM', Colors.red.shade100),
          _legendItem('Put OTM', Colors.blue.shade100),
        ],
      ),
    );
  }

  Widget _legendItem(String title, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, color: color),
        const SizedBox(width: 4),
        Text(
          title,
          style: const TextStyle(fontSize: 10),
        ),
      ],
    );
  }
}
