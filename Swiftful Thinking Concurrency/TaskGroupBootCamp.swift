//
//  TaskGroupBootCamp.swift
//  Swiftful Thinking Concurrency
//
//  Created by Giorgi Mekvabishvili on 27.12.25.
//

import SwiftUI
internal import Combine

class TaskGroupBootDataManager {
    
    func fetImagesWithAsyncLet() async throws -> [UIImage] {
        async let fetchImage1 = fetchImage(urlString: "https://picsum.photos/300")
        async let fetchImage2 = fetchImage(urlString: "https://picsum.photos/300")
        async let fetchImage3 = fetchImage(urlString: "https://picsum.photos/300")
        async let fetchImage4 = fetchImage(urlString: "https://picsum.photos/300")
        let (image1, image2, image3, image4) = await (try fetchImage1, try fetchImage2, try fetchImage3, try fetchImage4)
        return [image1, image2, image3, image4]
        
    }
    
    func fetchImageswithTaskGroup() async throws -> [UIImage] {
        
        let urlStrings = [
            "https://picsum.photos/300",
            "https://picsum.photos/300",
            "https://picsum.photos/300",
            "",
    
        ]
        
        return try await withThrowingTaskGroup(of: UIImage?.self) {
            group in var images: [UIImage] = []
            
            for urlString in urlStrings {
                group.addTask {
                    try? await self.fetchImage(urlString: urlString)
                    
                }
            }
            
            
            for try await image in group {
                if let image = image {
                    images.append(image)
                }
            }
            
            return images
        }
    }
    
    private func fetchImage(urlString: String) async throws -> UIImage {
        guard let url = URL(string: urlString) else {
            throw URLError(.badServerResponse)
        }
        do {
            let (data, _) = try await URLSession.shared.data(from: url, delegate: nil)
            if let image = UIImage(data: data) {
                return image
            } else {
                throw URLError(.badServerResponse)
            }
        }
        catch {
            throw error
        }
    }}

class TaskGroupBootCampViewModel: ObservableObject {
    @Published var images: [UIImage] = []
    let manager = TaskGroupBootDataManager()
    
    func getImage() async {
        if let images = try? await manager.fetchImageswithTaskGroup() {
            self.images.append(contentsOf: images)
        }
    }
}

struct TaskGroupBootCamp: View {
    let columns = [GridItem(.flexible()), GridItem(.flexible())]
    @StateObject private var viewModel =  TaskGroupBootCampViewModel()
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVGrid(columns: columns) {
                    ForEach(viewModel.images, id: \.self) { image in
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 150)
                    }
                    
                }
            }
            .navigationTitle("Task Group")
            .task {
                await viewModel.getImage()
            }
        }
    }
}

#Preview {
    TaskGroupBootCamp()
}
