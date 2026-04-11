import SwiftUI
import UIKit

struct SignInView: View {
    @EnvironmentObject var authViewLogic: AuthenticationViewLogic
    @State private var employeeNumber = ""
    @State private var password = ""

    var body: some View {
        ZStack {
            WeWorkAppBackground()
           
            ScrollView {
                VStack(spacing: 30) {
                    Spacer()
                    Image("WeWorkLogo")
                        .scaledToFit()
                        .frame(width: 220)

                    VStack(spacing: 14) {
                        WeWorkTextField(
                            label: "Employee Number",
                            placeholder: "Employee Number",
                            text: $employeeNumber)
                        WeWorkSecureField(
                            label: "Password",
                            placeholder: "password",
                            text: $password)
                       
                          
                            // error message
                       if authViewLogic.showError {
                            WeWorkErrorMessage(message: authViewLogic.errorMessage)
                        }

                        Button(action: signIn) {
                            if authViewLogic.isLoading {
                                ProgressView()
                                    .tint(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                            } else {
                                Text("Sign In")
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .foregroundColor(.white)
                                    .fontWeight(.semibold)
                            }
                        }
                        .background(Color(red: 128/255, green: 197/255, blue: 190/255))
                        .cornerRadius(8)
                        .disabled(authViewLogic.isLoading)

                        Button(action: {}) {
                            Text("Forgot password?")
                                .underline()
                                .font(.subheadline)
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
                 // Bottom register link
                HStack(spacing: 4) {
                    Text("Don't have an account?")
                        .foregroundColor(Color.white.opacity(0.8))
                        .font(.subheadline)
                    NavigationLink(destination: RegisterView()) {
                        Text("Register")
                            .underline()
                            .fontWeight(.semibold)
                            .foregroundColor(Color.white.opacity(0.9))
                            .font(.subheadline)
                    }
                }
                .padding(.bottom, 32)
             
            }
            VStack {
                Spacer()

               
            }
            
            WeWorkBackButton()
        }
        .navigationBarHidden(true)
    }

    private func signIn() {
        authViewLogic.signIn(
            employeeNumber: employeeNumber,
            password: password,
            
        )
    }
}


#Preview {
    NavigationStack {
        SignInView()
            .environmentObject(AuthenticationViewLogic())
    }
}
