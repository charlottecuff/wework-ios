import SwiftUI

struct RegisterView: View {
    @State private var firstname = ""
    @State private var surname = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var employeeNumber = ""
    @State private var companyCode = ""
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var authViewLogic: AuthenticationViewLogic

    let backgroundGradient = LinearGradient(
        colors: [
            Color(red: 4/255, green: 55/255, blue: 93/255),
            Color(red: 44/255, green: 93/255, blue: 125/255)
        ],
        startPoint: .top,
        endPoint: .bottom
    )

    var body: some View {
        ZStack {
            backgroundGradient.ignoresSafeArea()
            Image("BackgroundLines")
                .resizable(resizingMode: .tile)
                .blendMode(.screen)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 1) {
                    Image("WeWorkLogo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 220)

                    VStack(spacing: 14) {
                        WeWorkTextField(label: "Firstname",          placeholder: "firstname",       text: $firstname)
                        WeWorkTextField(label: "Surname",            placeholder: "surname",         text: $surname)
                        WeWorkTextField(label: "Email",              placeholder: "email",           text: $email, isEmail: true)
                        WeWorkSecureField(label: "Password",         placeholder: "password",        text: $password)
                        WeWorkSecureField(label: "Confirm Password", placeholder: "password",        text: $confirmPassword)
                        WeWorkTextField(label: "Employee Number",    placeholder: "employee number", text: $employeeNumber)
                        WeWorkTextField(label: "Company Code",       placeholder: "company code",    text: $companyCode)

                        if authViewLogic.showError {
                            Text(authViewLogic.errorMessage)
                                .foregroundColor(.red)
                                .font(.caption)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        Spacer().frame(height: 8)

                        if authViewLogic.isLoading {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Button(action: register) {
                                Text("Done")
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 45)
                                    .background(Color(red: 128/255, green: 197/255, blue: 190/255))
                                    .foregroundColor(.white)
                                    .fontWeight(.semibold)
                                    .cornerRadius(6)
                            }
                        }
                    }
                    .padding(24)
                    .background(Color(red: 90/255, green: 155/255, blue: 122/255).opacity(0.3))
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
                }
                // Back button to logout view
               VStack {
                   HStack {
                       Button {
                           dismiss()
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

    private func register() {
        authViewLogic.register(
            firstname: firstname,
            surname: surname,
            email: email,
            password: password,
            companyCode: companyCode,
            confirmPassword: confirmPassword,
            employeeNumber: employeeNumber
        )
    }
}

#Preview {
    NavigationStack {
        RegisterView()
    }
    .environmentObject(AuthenticationViewLogic())
}
