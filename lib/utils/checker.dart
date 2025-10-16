


void pregnacyCheckAction(String status, Function tryingToConceive, Function pregnant, Function haveBaby) {
  if (status == "notpregnant") {
    tryingToConceive();
  } else if (status == "pregnant") {
    pregnant();
  } else if (status == "withbaby") {
    haveBaby();
  }
}