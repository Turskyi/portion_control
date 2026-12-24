enum HomeWidgetKey {
  weight,
  consumed,
  portionControl,
  textLastUpdated,
  textRecommendation,
  locale,
  image,
  imageMidpoint,
  imageLineChart;

  String get stringValue {
    switch (this) {
      case HomeWidgetKey.weight:
        return 'text_weight';
      case HomeWidgetKey.consumed:
        return 'text_consumed';
      case HomeWidgetKey.portionControl:
        return 'text_portion_control';
      case HomeWidgetKey.textLastUpdated:
        return 'pc_text_last_updated';
      case HomeWidgetKey.textRecommendation:
        return 'pc_text_recommendation';
      case HomeWidgetKey.locale:
        return 'pc_text_locale';
      case HomeWidgetKey.image:
        return 'pc_image';
      case HomeWidgetKey.imageMidpoint:
        return 'pc_midpoint_image';
      case HomeWidgetKey.imageLineChart:
        return 'pc_line_chart_image';
    }
  }
}
