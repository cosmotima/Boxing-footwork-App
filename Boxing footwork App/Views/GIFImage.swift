import SwiftUI
import UIKit

struct GIFImage: UIViewRepresentable {
    let name: String
    
    func makeUIView(context: Context) -> UIImageView {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.backgroundColor = .white
        
        // Load the GIF from the bundle
        if let path = Bundle.main.path(forResource: name, ofType: "gif") {
            let url = URL(fileURLWithPath: path)
            if let gifData = try? Data(contentsOf: url),
               let source =  CGImageSourceCreateWithData(gifData as CFData, nil) {
                
                let frameCount = CGImageSourceGetCount(source)
                var images: [UIImage] = []
                var totalDuration: TimeInterval = 0
                
                // Extract frames and durations
                for i in 0..<frameCount {
                    if let cgImage = CGImageSourceCreateImageAtIndex(source, i, nil) {
                        let image = UIImage(cgImage: cgImage)
                        images.append(image)
                        
                        // Get frame duration
                        if let properties = CGImageSourceCopyPropertiesAtIndex(source, i, nil) as? [String: Any],
                           let gifProperties = properties[kCGImagePropertyGIFDictionary as String] as? [String: Any] {
                            
                            var frameDuration: TimeInterval = 0.1 // Default duration
                            
                            if let unclampedDelay = gifProperties[kCGImagePropertyGIFUnclampedDelayTime as String] as? Double {
                                frameDuration = unclampedDelay
                            } else if let delay = gifProperties[kCGImagePropertyGIFDelayTime as String] as? Double {
                                frameDuration = delay
                            }
                            
                            totalDuration += frameDuration
                        }
                    }
                }
                
                imageView.animationImages = images
                imageView.animationDuration = totalDuration
                imageView.animationRepeatCount = 0 // 0 means infinite
                imageView.startAnimating()
            }
        }
        
        return imageView
    }
    
    func updateUIView(_ uiView: UIImageView, context: Context) {}
} 