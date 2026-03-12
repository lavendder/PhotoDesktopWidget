import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = PhotoPlayerViewModel()

    var body: some View {
        ZStack {
            Color.black

            if let image = viewModel.currentImage {
                Image(nsImage: image)
                    .resizable()
                    .interpolation(.high)
                    .antialiased(true)
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 400, height: 400)
                    .clipped()
                    .id(viewModel.currentIndex)
                    .transition(.opacity)
                    .animation(.easeInOut(duration: 0.6), value: viewModel.currentIndex)
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "photo.on.rectangle.angled")
                        .font(.system(size: 40))
                        .foregroundColor(.white.opacity(0.5))
                    Text("右键选择照片文件夹")
                        .foregroundColor(.white.opacity(0.5))
                        .font(.callout)
                }
            }
        }
        .frame(width: 400, height: 400)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .contextMenu {
            Button("选择文件夹…") {
                viewModel.selectFolder()
            }

            Divider()

            Button("上一张") {
                viewModel.previous()
            }
            .disabled(!viewModel.hasPhotos)

            Button(viewModel.isPlaying ? "暂停" : "播放") {
                viewModel.togglePlayPause()
            }
            .disabled(!viewModel.hasPhotos)

            Button("下一张") {
                viewModel.next()
            }
            .disabled(!viewModel.hasPhotos)

            Divider()

            if viewModel.hasPhotos {
                Text("\(viewModel.displayIndex) / \(viewModel.totalCount)")
            }

            Divider()

            Button("退出") {
                NSApplication.shared.terminate(nil)
            }
        }
        .ignoresSafeArea()
        .background(WindowAccessor())
    }
}

#Preview {
    ContentView()
        .frame(width: 400, height: 400)
}
