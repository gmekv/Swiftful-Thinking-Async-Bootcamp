//
//  AsyncAwaitBootcamp.swift
//  Swiftful Thinking Concurrency
//
//  Created by Giorgi Mekvabishvili on 25.12.25.
//

import SwiftUI
internal import Combine


class AsyncAwaitBootcampViewModel: ObservableObject {
    
    @Published var dataArray: [String] = []
    
    func addTitle() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            self.dataArray.append("Title2 : \(Thread.current)")
        }
        self.dataArray.append("Title1 : \(Thread.current)")
    }
    
    func addTitle3() {
        DispatchQueue.global().asyncAfter(deadline: .now() + 2) {
            let title = "Title : \(Thread.current)"
            DispatchQueue.main.async {
                self.dataArray.append(title)
            }
            }
        
        }
    
    
    func addAuthor() async {
        let author1 = "Author1 : \(Thread.current)"
        self.dataArray.append(author1)
        
      try? await  Task.sleep(nanoseconds: 2_000_000_000)
        
        let author2 = "Author2  \(Thread.current)"
        
        await MainActor.run {
            self.dataArray.append(author2)
            let author3 = "Author3 : \(Thread.current)"
            self.dataArray.append(author3)
        }
        
        await addSomething()
        
    }
    
    func addSomething() async {
        try? await Task.sleep(nanoseconds: 2_000_000_000)
        
        
        let something1 = "something2  \(Thread.current)"
        
        await MainActor.run {
            self.dataArray.append(something1)
            let something2 = "something3 : \(Thread.current)"
            self.dataArray.append(something2)
        }
    }
    }


struct AsyncAwaitBootcamp: View {
    @StateObject private var viewModel = AsyncAwaitBootcampViewModel()
    
    
    var body: some View {
        List {
            ForEach(viewModel.dataArray, id: \.self) { data in
                Text(data)
            }
        }
        .onAppear {
            viewModel.addTitle()
            viewModel.addTitle3()
            Task {
              await  viewModel.addAuthor()
            }
        }
    }
}

#Preview {
    AsyncAwaitBootcamp()
}
