//
//  RegistrationView.swift
//  FineGuard
//
//  Created by Onyekachi Darlington Okanu on 16/03/2026.
//
import SwiftUI

struct RegistrationView: View {
    
    @Binding var user: User?

    @State private var name = ""
    @State private var email = ""
    @State private var vehicleReg = ""
    @State private var vehicleType = ""

    var body: some View {

        VStack(spacing: 20) {

            Text("FineGuard Registration")
                .font(.title)

            TextField("Name", text: $name)
                .textFieldStyle(RoundedBorderTextFieldStyle())

            TextField("Email", text: $email)
                .textFieldStyle(RoundedBorderTextFieldStyle())

            TextField("Vehicle Registration", text: $vehicleReg)
                .textFieldStyle(RoundedBorderTextFieldStyle())

            TextField("Vehicle Type", text: $vehicleType)
                .textFieldStyle(RoundedBorderTextFieldStyle())

            Button("Register") {

                let newUser = User(
                    name: name,
                    email: email,
                    vehicleReg: vehicleReg,
                    vehicleType: vehicleType
                )

                UserManager.shared.saveUser(newUser)

                user = newUser
            }
        }
        .padding()
    }
}
