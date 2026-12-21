import 'package:flutter/material.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:portion_control/domain/enums/gender.dart';
import 'package:portion_control/domain/models/pediatric_bmi_tables.dart';

class GrowthChartDataTable extends StatelessWidget {
  const GrowthChartDataTable({super.key});

  @override
  Widget build(BuildContext context) {
    final String yearsSuffix = translate(
      'healthy_weight.growth_chart_years_old_suffix',
    );

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 16,
        columns: <DataColumn>[
          DataColumn(
            label: Text(translate('healthy_weight.growth_chart_col_age')),
          ),
          DataColumn(
            label: Text(translate('healthy_weight.growth_chart_col_boys')),
          ),
          DataColumn(
            label: Text(translate('healthy_weight.growth_chart_col_girls')),
          ),
        ],
        rows: List<DataRow>.generate(16, (int index) {
          final int age = index + 2;
          final (double boysMin, double boysMax)? boys =
              PediatricBmiTables.getHealthyBmiRange(
                ageInYears: age,
                gender: Gender.male,
              );
          final (double girlsMin, double girlsMax)? girls =
              PediatricBmiTables.getHealthyBmiRange(
                ageInYears: age,
                gender: Gender.female,
              );
          return DataRow(
            cells: <DataCell>[
              DataCell(Text('$age $yearsSuffix')),
              DataCell(Text('${boys?.$1} – ${boys?.$2}')),
              DataCell(Text('${girls?.$1} – ${girls?.$2}')),
            ],
          );
        }),
      ),
    );
  }
}
