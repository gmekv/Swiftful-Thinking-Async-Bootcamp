//
//  TaskBootcamp.swift
//  Swiftful Thinking Concurrency
//
//  Created by Giorgi Mekvabishvili on 26.12.25.
//

import SwiftUI
internal import Combine


class TaskBootcampViewModel: ObservableObject {
    @Published var image: UIImage? = nil
    @Published var image2: UIImage? = nil

    func fetchImage() async {
        do {
            guard let url = URL(string: "https://picsum.photos/205") else {return}
            let (data, _) = try await URLSession.shared.data(from: url, delegate: nil)
            await MainActor.run {
                self.image = UIImage(data: data)
            }
        }
        catch {
            print(error.localizedDescription)
        }
    }
    func fetchImage2() async {
        do {
            guard let url = URL(string: "https://picsum.photos/201") else {return}
            let (data, _) = try await URLSession.shared.data(from: url, delegate: nil)
            self.image2 = UIImage(data: data)
        }
        catch {
            print(error.localizedDescription)
        }
    }
}




struct TaskBootcamp: View {
    @StateObject private var viewModel = TaskBootcampViewModel()
    @State private var fetchIMageTask: Task<(), Never>? = nil
    
    var body: some View {
        VStack(spacing: 40) {
            if let image = viewModel.image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 200, height: 200)
            }
            if let image = viewModel.image2 {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 200, height: 200)
            }
        }
        .task {
            await viewModel.fetchImage()
            await viewModel.fetchImage2()
        }
        
//        .onDisappear {
//            fetchIMageTask?.cancel()
//        }
//        .onAppear{
//            fetchIMageTask = Task {
//                await viewModel.fetchImage()
//                
//                
//                //                Task {
//                //
//                //                    await viewModel.fetchImage()
//                //                }
//                //
//                //                Task {
//                //                    await viewModel.fetchImage()
//                //                    await viewModel.fetchImage2()
//                
//            }
//        }
    }}


#Preview {
    TaskBootcamp()
}
