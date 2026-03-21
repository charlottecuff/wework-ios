import SwiftUI

struct RegisterView: View {
    @State private var name = ""
    @State private var surname = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var employeeNumber = ""
    @Environment(\.dismiss) private var dismiss
     @EnvironmentObject var authenticationViewLogic: AuthenticationViewLogic
    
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
            //background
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
                        //.padding(.top, 40)
                        //.padding(.bottom, 10)

                    VStack(spacing: 14) { 
                        WeWorkTextField(label: "Name",               placeholder: "name",            text: $name)
                        WeWorkTextField(label: "Surname",            placeholder: "surname",         text: $surname)
                        WeWorkTextField(label: "Email",              placeholder: "email",           text: $email,          isEmail: true)
                      
                        WeWorkSecureField(label: "Password", placeholder: "password",        text: $password)
                        
                        WeWorkSecureField(label: "Confirm Password", placeholder: "password",        text: $confirmPassword)
                        
                        WeWorkTextField(label: "Employee Number",    placeholder: "employee number", text: $employeeNumber, isNumber: true)

                        if authenticationViewLogic.showError {
                            Text(authenticationViewLogic.errorMessage)
                                .foregroundColor(.red)
                                .font(.caption)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                      
                        Spacer().frame(height: 8)

                       //  show loading spinner or button UI extra
                        if authenticationViewLogic.isLoading {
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
            }
        }
        .navigationBarHidden(true)
    }

    private func register() {
        authenticationViewLogic.register(
            name: name,
            surname: surname,
            email: email,
            password: password,
            confirmPassword: confirmPassword,
            employeeNumber: employeeNumber
        )
        
    }
}

// Reusable text field component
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
                       .keyboardType(isEmail ? .emailAddress : isNumber ? .asciiCapable :              .default)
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

#Preview {
    NavigationStack {
        RegisterView()
    }
    .environmentObject(AuthenticationViewLogic())
}
