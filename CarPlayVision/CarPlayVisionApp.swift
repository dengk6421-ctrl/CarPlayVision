import SwiftUI
import PhotosUI
import UIKit

@main
struct CarPlayVisionApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}

struct Wallpaper: Identifiable {
    let id: String
    let title: String
    let category: String
    let symbol: String
    let colors: [Color]

    static let samples: [Wallpaper] = [
        Wallpaper(
            id: "1",
            title: "雪山日出",
            category: "自然",
            symbol: "mountain.2.fill",
            colors: [.blue, .purple, .orange]
        ),
        Wallpaper(
            id: "2",
            title: "海边日落",
            category: "海洋",
            symbol: "water.waves",
            colors: [.orange, .pink, .purple]
        ),
        Wallpaper(
            id: "3",
            title: "森林秘境",
            category: "自然",
            symbol: "tree.fill",
            colors: [.green, .teal, .blue]
        ),
        Wallpaper(
            id: "4",
            title: "城市夜景",
            category: "城市",
            symbol: "building.2.fill",
            colors: [.black, .blue, .purple]
        ),
        Wallpaper(
            id: "5",
            title: "星空银河",
            category: "星空",
            symbol: "moon.stars.fill",
            colors: [.black, .indigo, .purple]
        ),
        Wallpaper(
            id: "6",
            title: "热带海岛",
            category: "海洋",
            symbol: "sun.max.fill",
            colors: [.cyan, .blue, .green]
        )
    ]
}

struct ContentView: View {
    @State private var selectedCategory = "全部"
    @State private var favorites: Set<String> = []
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var importedImage: UIImage?

    private let categories = [
        "全部", "自然", "海洋", "城市", "星空"
    ]

    private var filteredWallpapers: [Wallpaper] {
        if selectedCategory == "全部" {
            return Wallpaper.samples
        }

        return Wallpaper.samples.filter {
            $0.category == selectedCategory
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("CarPlay Vision")
                            .font(.largeTitle)
                            .bold()

                        Text("高清风景壁纸收藏与预览")
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 12)
                }

                Section("壁纸分类") {
                    Picker("分类", selection: $selectedCategory) {
                        ForEach(categories, id: \.self) { category in
                            Text(category).tag(category)
                        }
                    }
                    .pickerStyle(.menu)
                }

                Section("风景壁纸") {
                    ForEach(filteredWallpapers) { wallpaper in
                        WallpaperRow(
                            wallpaper: wallpaper,
                            isFavorite: favorites.contains(wallpaper.id),
                            toggleFavorite: {
                                if favorites.contains(wallpaper.id) {
                                    favorites.remove(wallpaper.id)
                                } else {
                                    favorites.insert(wallpaper.id)
                                }
                            }
                        )
                    }
                }

                Section("导入自己的壁纸") {
                    PhotosPicker(
                        selection: $selectedPhoto,
                        matching: .images
                    ) {
                        Label("从相册选择图片", systemImage: "photo")
                    }

                    if let image = importedImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 220)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }

                Section("说明") {
                    Text("支持导入自己的高清风景图片，并在应用内预览。")
                    Text("CarPlay Vision 当前为壁纸预览应用，不能直接替换宝马原厂 CarPlay 系统背景。")
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("风景壁纸")
            .onChange(of: selectedPhoto) { newItem in
                guard let newItem = newItem else {
                    return
                }

                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        importedImage = image
                    }
                }
            }
        }
    }
}

struct WallpaperRow: View {
    let wallpaper: Wallpaper
    let isFavorite: Bool
    let toggleFavorite: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                LinearGradient(
                    colors: wallpaper.colors,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                Image(systemName: wallpaper.symbol)
                    .font(.system(size: 55))
                    .foregroundColor(.white.opacity(0.9))
            }
            .frame(height: 150)
            .clipShape(RoundedRectangle(cornerRadius: 14))

            HStack {
                VStack(alignment: .leading) {
                    Text(wallpaper.title)
                        .font(.headline)

                    Text(wallpaper.category)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()

                Button(action: toggleFavorite) {
                    Image(systemName: isFavorite ? "star.fill" : "star")
                        .foregroundColor(isFavorite ? .yellow : .gray)
                        .font(.title2)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 6)
    }
}
