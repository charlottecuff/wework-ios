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
                            Text("Employee Number")
                                .foregroundColor(.white)
                            TextField("number", text: $employeeNumber)
                                .padding(12)
                                .background(Color.white)
                                .cornerRadius(6)
                                .keyboardType(.numberPad)
                            Text("Password")
                                .foregroundColor(.white)
                            SecureField("password", text: $password)
                                .padding(12)
                                .background(Color.white)
                                .cornerRadius(6)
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
}

#Preview {
    NavigationStack {
        SignInView()
    }
}
