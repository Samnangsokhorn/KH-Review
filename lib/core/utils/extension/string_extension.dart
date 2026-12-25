extension StringExtension on String {
  // formart :
  //  one digit = 01
  //  many digits = 35
  String? get appendZeroPrefix {
    return length <= 1 ? "0$this" : this;
  }
}
