enum SignupAccountType {
  egyptian,
  foreigner,
}

class OtpVerificationArgs {
  const OtpVerificationArgs({
    this.email = '',
  });

  final String email;
}
