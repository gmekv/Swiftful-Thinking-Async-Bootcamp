//
//  SebdableBootCamp.swift
//  Swiftful Thinking Concurrency
//
//  Created by Giorgi Mekvabishvili on 03.01.26.
//

import SwiftUI
internal import Combine

actor CurrentUserManager {
    func updateDatabase(userinfo: String) {
        
    }
}

class SendableBootCampViewModel: ObservableObject {
    let manager =  CurrentUserManager()
    func updateCUrrentUSerInfo() async {
        let info = ("info")
        await manager.updateDatabase(userinfo: info)
    }
}

struct SebdableBootCamp: View {
    @StateObject private var viewModel = SendableBootCampViewModel()
    
    var body: some View {
        Text(/*@START_MENU_TOKEN@*/"Hello, World!"/*@END_MENU_TOKEN@*/)
            .task {
                
            }
    }
}

#Preview {
    SebdableBootCamp()
}
