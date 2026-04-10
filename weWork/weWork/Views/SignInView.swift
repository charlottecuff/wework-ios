import SwiftUI
import UIKit

struct SignInView: View {
    @EnvironmentObject var authViewLogic: AuthenticationViewLogic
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

            // Back button to logout view
            VStack {
                HStack {
                    Button {
                        // Navigate back
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .semibold))
                            Text("Back")
                                .font(.system(size: 16, weight: .medium))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                    }
                    Spacer()
                }
                .padding(.top, 50)
                .padding(.horizontal, 20)
                
                Spacer()
            }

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
                            Text(authViewLogic.errorMessage)
                                .foregroundColor(.red)
                                .font(.caption)
                                .frame(maxWidth: .infinity, alignment: .leading)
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
        .navigationDestination(isPresented: .constant(authViewLogic.userRole == .manager || authViewLogic.userRole == .admin)) {
            MainTabManagerView()
                .environmentObject(authViewLogic)
                .navigationBarHidden(true)
        }
        .navigationDestination(isPresented: .constant(authViewLogic.userRole == .employee)) {
            MainTabView()
                .environmentObject(authViewLogic)
                .navigationBarHidden(true)
        }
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
