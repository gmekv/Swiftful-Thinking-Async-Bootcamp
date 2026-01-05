//
//  GlobalActorBootcamp.swift
//  Swiftful Thinking Concurrency
//
//  Created by Giorgi Mekvabishvili on 31.12.25.
//

import SwiftUI
internal import Combine

@globalActor struct MyFirstGlobalActor {
    static var shared = MynewDataManager()
}

actor MynewDataManager {
    func getDataFromDatabase() -> [String] {
        return ["One", "Two", "Five", "Six", "Seven"]
    }
}

class GlobalActorBootCampViewModel: ObservableObject {
    
    @Published var dataArray: [String] = []
    let manager = MyFirstGlobalActor.shared
    
    @MyFirstGlobalActor func getData() async {
        
            let data = await manager.getDataFromDatabase()
            await MainActor.run {
                self.dataArray = data
        }
    }
}


struct GlobalActorBootcamp: View {
    @StateObject private var viewModel = GlobalActorBootCampViewModel()
    
    var body: some View {
        ScrollView {
            VStack {
                ForEach(viewModel.dataArray, id: \.self) {
                    Text($0)
                        .font(.headline)
                }
            }
        }
        .task {
            await viewModel.getData()
        }
    }
}

#Preview {
    GlobalActorBootcamp()
}
