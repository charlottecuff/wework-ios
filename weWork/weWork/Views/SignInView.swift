import SwiftUI
import UIKit

struct SignInView: View {
    @State private var employeeNumber = ""
    @State private var password = ""
    let backgroundGradient = LinearGradient(
            colors: [
                Color(red: 4/255, green: 55/255, blue: 93/255), // dark blue top
                Color(red: 44/255, green: 93/255, blue: 125/255)  // darker blue bottom
            ],
            startPoint: .top,
            endPoint: .bottom
        )

    var body: some View {
        ZStack {
            //background
            backgroundGradient.ignoresSafeArea()
            Image("BackgroundLines")
                .resizable(resizingMode: .tile)
                .blendMode(.screen)
                .ignoresSafeArea()
            ScrollView{
                VStack(spacing: 30) {
                    Spacer()
                    
                    Image("WeWorkLogo")
                        .scaledToFit()
                        .frame(width: 220)
                    
                  
                    VStack(spacing: 14) {
                        WeWorkTextField(label: "Employee Number",               placeholder: "Employee Number",            text: $employeeNumber)
                        WeWorkSecureField(label: "Password", placeholder: "password",        text: $password)
                            Button(action: signIn) {
                                Text("Sign In")
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color(red: 128/255, green: 197/255, blue: 190/255))
                                    .foregroundColor(.white)
                                    .fontWeight(.semibold)
                                    .cornerRadius(8)
                            }
                        Button(action: {}) {
                            Text("Forgot password?")
                                .underline()
                                .font(.subheadline)
                                .background(Color(red: 90/255, green: 155/255, blue: 122/255).opacity(0.3))
                                .foregroundColor(.white)
                                .fontWeight(.semibold)
                              
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(24)
                    .background(Color(red: 90/255, green: 155/255, blue: 122/255).opacity(0.3))
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
                }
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
        //todo
    }
    struct WeWorkTextField: View {
        let label: String
        let placeholder: String
        @Binding var text: String
        var isEmail = false
        var isNumber = false

        var body: some View {
            VStack(alignment: .leading, spacing: 6) {
                Text(label)
                    .foregroundColor(.white)
                    .font(.subheadline)
                    .frame(maxWidth: .infinity, alignment: .leading)

                ZStack(alignment: .leading) {
                    if text.isEmpty {
                        Text(placeholder)
                            .foregroundColor(.gray)
                            .padding(.leading, 16)
                    }
                    TextField("", text: $text)
                        .padding(12)
                        .foregroundColor(.black)
                        .keyboardType(isEmail ? .emailAddress : isNumber ? .numberPad : .default)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                }
                .frame(maxWidth: .infinity)
                .background(Color.white)
                .cornerRadius(6)
            }
            .frame(maxWidth: .infinity)
        }
    }

    // Reusable secure field component
    struct WeWorkSecureField: View {
        let label: String
        let placeholder: String
        @Binding var text: String

        var body: some View {
            VStack(alignment: .leading, spacing: 6) {
                Text(label)
                    .foregroundColor(.white)
                    .font(.subheadline)
                    .frame(maxWidth: .infinity, alignment: .leading)

                ZStack(alignment: .leading) {
                    if text.isEmpty {
                        Text(placeholder)
                            .foregroundColor(.gray)
                            .padding(.leading, 16)
                    }
                    SecureField("", text: $text)
                        .padding(12)
                        .foregroundColor(.black)
                        .textContentType(.password)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                }
                .frame(maxWidth: .infinity)
                .background(Color.white)
                .cornerRadius(6)
            }
            .frame(maxWidth: .infinity)
        }
    }
    
}


#Preview {
    NavigationStack {
        SignInView()
    }
}
