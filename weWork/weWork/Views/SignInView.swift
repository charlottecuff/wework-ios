import SwiftUI

struct SignInView: View {
    @State private var employeeNumber = ""
    @State private var password = ""

    var body: some View {
        ZStack {
            Color("BackgroundColor").ignoresSafeArea()

            VStack(spacing: 30) {
                Spacer()

                Image("wework-logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 240)

                // Form card
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Employee Number")
                            .foregroundColor(.white)
                            .font(.subheadline)
                        TextField("number", text: $employeeNumber)
                            .padding(12)
                            .background(Color.white)
                            .cornerRadius(6)
                            .keyboardType(.numberPad)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Password")
                            .foregroundColor(.white)
                            .font(.subheadline)
                        SecureField("password", text: $password)
                            .padding(12)
                            .background(Color.white)
                            .cornerRadius(6)
                    }

                    Button(action: signIn) {
                        Text("Sign In")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color("OrangeColor"))
                            .foregroundColor(.white)
                            .fontWeight(.semibold)
                            .cornerRadius(8)
                    }
                    .padding(.top, 8)

                    Button(action: {}) {
                        Text("Forgot password?")
                            .underline()
                            .font(.subheadline)
                            .foregroundColor(Color("OrangeColor"))
                    }
                }
                .padding(24)
                .background(Color("CardColor"))
                .cornerRadius(16)
                .padding(.horizontal, 24)

                Spacer()

                // Bottom register link
                HStack(spacing: 4) {
                    Text("Don't have an account?")
                        .foregroundColor(Color("OrangeColor"))
                        .font(.subheadline)
                    NavigationLink(destination: RegisterView()) {
                        Text("Register")
                            .underline()
                            .fontWeight(.semibold)
                            .foregroundColor(Color("OrangeColor"))
                            .font(.subheadline)
                    }
                }
                .padding(.bottom, 32)
            }
        }
        .navigationBarHidden(true)
    }

    private func signIn() {
        // hook to AuthViewModel
    }
}

#Preview {
    NavigationStack {
        SignInView()
    }
}