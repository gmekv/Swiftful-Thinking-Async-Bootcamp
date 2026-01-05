//
//  DownloadImageAsync.swift
//  Swiftful Thinking Concurrency
//
//  Created by Giorgi Mekvabishvili on 22.12.25.
//

import SwiftUI
internal import Combine


class DownloadImageAsyncImageLoader {
    let url = URL(string: "https://picsum.photos/200")!
    func handleResponse(data: Data?, response: URLResponse?) -> UIImage? {
        guard
            let data = data,
            let image = UIImage(data: data),
            let response = response as? HTTPURLResponse,
            response.statusCode >= 200 && response.statusCode < 300 else
        {
            return nil
        }
        return image
    }
    
    func downloadWithEscaping(completion: @escaping (_ image: UIImage?, _ error: Error?) -> Void) {
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            let image = self?.handleResponse(data: data, response: response)
            
            completion(image, error)
        }
        .resume()
    }
    
    func downloadWithCombine() -> AnyPublisher<UIImage?, Error> {
        URLSession.shared.dataTaskPublisher(for: url)
            .map(handleResponse)
            .mapError({ $0 })
            .eraseToAnyPublisher()
    }
    
    func donloadWithAsync() async throws -> UIImage? {
        do {
            let (data, response) = try await URLSession.shared.data(from: url, delegate: nil)
          return handleResponse(data: data, response: response)
        } catch {
            throw error
        }
        
    }
}

class DownloadImageAsyncViewModel: ObservableObject {
    
    @Published var image: UIImage? = nil
    let loader = DownloadImageAsyncImageLoader()
    var cancllables = Set<AnyCancellable>()
    
    func fetchIMage() async {
        //
        //        loader.downloadWithEscaping { [weak self] image, error in
        //            DispatchQueue.main.async {
        //                self?.image = image
        //            }}
        
        //        loader.downloadWithCombine()
        //            .sink { _ in
        //
        //            } receiveValue: {[weak self] image in
        //                DispatchQueue.main.async {
        //                    self?.image = image
        //                }
        //            }
        //            .store(in: &cancllables)
        
        
        
        let image = try? await loader.donloadWithAsync()
       await MainActor.run {
            self.image = image
        }
    }
    }


struct DownloadImageAsync: View {
    
    @StateObject private var viewModel =  DownloadImageAsyncViewModel()
    
    var body: some View {
        ZStack {
            if let image = viewModel.image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 250, height: 250)
            }
        }
        .onAppear {
            
            Task {
                await viewModel.fetchIMage()
            }
        }
    }
}

#Preview {
    DownloadImageAsync()
}
