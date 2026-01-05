//
//  DoCatchTryThorw.swift
//  Swiftful Thinking Concurrency
//
//  Created by Giorgi Mekvabishvili on 22.12.25.
//

import SwiftUI
internal import Combine



class DoCatchTryThrowDataManager {
    let isActive: Bool = true
    
    func getTitle() -> (title: String?, error: Error?) {
        if isActive {
            return ("New text!", nil)
        } else {
            return (nil, URLError(.badURL))
        }
    }
    
    func getTitle2() -> Result<String, Error> {
        if isActive {
            return .success("NEW Text")
        } else {
            return .failure(URLError(.appTransportSecurityRequiresSecureConnection))
        }
    }
    
    func getTitle3() throws -> String {
        if isActive {
            return "new text"
        }
        else {
            throw URLError(.badServerResponse)
        }
    }
    
    func getTitle4() throws -> String {
        if isActive {
            return "final text"
        }
        else {
            throw URLError(.badServerResponse)
        }
    }
    
}

//
class DoCatchTryThrowViewModel: ObservableObject {
    @Published var text: String = "Starting Text"
    let manager = DoCatchTryThrowDataManager()
    
    func fetchTitle() {
        //        let returnedValue = manager.getTitle()
        //        if  let newtitle = returnedValue.title {
        //            self.text = newtitle
        //        } else if let error = returnedValue.error {
        //            self.text = error.localizedDescription
        //        }
        //        let result = manager.getTitle2()
        //        switch result {
        //        case .success(let newTitle) :
        //            self.text = newTitle
        //        case .failure(let error):
        //            self.text = error.localizedDescription
        //
        //        }
        
        let newTitle = try? manager.getTitle3()
        if let newTitle = newTitle {
            self.text = newTitle
        }
        
//        do {
//            let newTitle = try manager.getTitle3()
//            self.text = newTitle
//            let finalTitle = try manager.getTitle4()
//            self.text = finalTitle
//        } catch  {
//            self.text = error.localizedDescription
//        }
    }
}



struct DoCatchTryThorw: View {
    @StateObject private var viewModel = DoCatchTryThrowViewModel()
    
    var body: some View {
        Text(viewModel.text)
            .frame(width: 300, height: 300)
            .background(Color.blue)
            .onTapGesture {
                viewModel.fetchTitle()
            }
    }
}

#Preview {
    DoCatchTryThorw()
}
