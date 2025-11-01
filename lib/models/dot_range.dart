enum DotRangeOption {
  week,
  month,
  year;

  String get label {
    switch (this) {
      case DotRangeOption.week:
        return '1 week';
      case DotRangeOption.month:
        return '1 month';
      case DotRangeOption.year:
        return '1 year';
    }
  }

  static DotRangeOption fromStorage(String? value) {
    switch (value) {
      case 'week':
        return DotRangeOption.week;
      case 'month':
        return DotRangeOption.month;
      case 'year':
        return DotRangeOption.year;
      default:
        return DotRangeOption.month;
    }
  }
}
