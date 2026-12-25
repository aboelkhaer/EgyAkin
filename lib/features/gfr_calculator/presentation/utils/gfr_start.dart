/// What the GFR calculator is filled with when it opens from a patient's file.
class GfrStart {
  const GfrStart({this.age, this.gender, this.creatinine, this.creatinineDate});

  final int? age;

  /// `male` or `female`, as the server writes it.
  final String? gender;

  /// In mg/dL.
  final num? creatinine;
  final DateTime? creatinineDate;

  bool get isEmpty => age == null && gender == null && creatinine == null;
}
