//
//  CheckedContinuationBootcamp.swift
//  Swiftful Thinking Concurrency
//
//  Created by Giorgi Mekvabishvili on 27.12.25.
//

import SwiftUI
internal import Combine


enum ImageError: Error {
    case imageNotFound
}



class CheckedContinuationBootcampNetworkManager {
    func getData(url: URL) async throws -> Data {
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            return data
        }
        
        catch {
            throw error
        }
    }
    func getData2(url: URL) async throws -> Data {
        return try await withCheckedThrowingContinuation { continuation in
            URLSession.shared.dataTask(with: url) { data, response, error in
                if let data = data {
                    continuation.resume(returning: data)
                    
                } else if let error = error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(throwing: URLError(.badURL))
                }
            }
            .resume()
        }
    }
    
    func getHeartImageFromDatabase(completionHandler: @escaping (_ image: UIImage) -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            completionHandler(UIImage(systemName: "heart.fill")!)
        }
    }

    
    func getHeartImageFromDatabase() async throws -> UIImage {
        try await withCheckedThrowingContinuation { continuation in
            DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                if let image = UIImage(systemName: "heart.fill") {
                    continuation.resume(returning: image)
                } else {
                    continuation.resume(throwing: ImageError.imageNotFound)
                }
            }
        }
    }
        }
    

class CheckedContinuationBootcampViewModel: ObservableObject {
    
    @Published var image: UIImage? = nil
    let networkManager = CheckedContinuationBootcampNetworkManager()
    
    func getImage() async {
        guard let url = URL(string: "https://picsum.photos/300") else {return}
        
        do {
            let data = try await  networkManager.getData2(url: url)
            if let image = UIImage(data: data) {
                await MainActor.run {
                    self.image = image
                }
            }
        } catch {
            
        }
    }
    
    func getHeartImage() async {
        networkManager.getHeartImageFromDatabase {[weak self] image in
            self?.image = image
        }}
    
        func getHeartImagecont() async {
            do {
                self.image = try await networkManager.getHeartImageFromDatabase()
                    print("Got image!")
                } catch {
                    print("Error: \(error)")
                }
        }
    }


struct CheckedContinuationBootcamp: View {
    
    @StateObject private var viewModel = CheckedContinuationBootcampViewModel()
    
    var body: some View {
        
        ZStack {
            if let image = viewModel.image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 200, height: 200)
            }
        }
        .task {
            await viewModel.getHeartImagecont()
        }
    }
}

#Preview {
    CheckedContinuationBootcamp()
}
