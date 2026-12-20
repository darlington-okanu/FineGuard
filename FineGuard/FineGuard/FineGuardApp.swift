//
//  FineGuardApp.swift
//  FineGuard
//
//  Created by Onyekachi Darlington Okanu on 13/11/2025.
//

import SwiftUI

@main
struct FineGuardApp: App {

    @State private var user: User? = UserManager.shared.loadUser()

    var body: some Scene {

        WindowGroup {

            if user == nil {

                RegistrationView(user: $user)

            } else {

                ContentView()
            }
        }
    }
}
