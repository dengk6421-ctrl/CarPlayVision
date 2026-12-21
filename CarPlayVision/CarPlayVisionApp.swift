import SwiftUI
import PhotosUI

@main
struct CarPlayVisionApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}

struct Wallpaper: Identifiable, Hashable {
    let id: UUID
    let title: String
    let category: String
    let imageName: String
    var isFavorite: Bool = false

    init(title: String, category: String, imageName: String, isFavorite: Bool = false) {
        self.id = UUID()
        self.title = title
        self.category = category
        self.imageName = imageName
        self.isFavorite = isFavorite
    }
}

struct ContentView: View {
    @State private var selectedCategory = "全部"
    @State private var showImporter = false
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var importedImage: UIImage?
    @State private var favorites: Set<String> = []

    private let categories = ["全部", "自然", "公路", "城市", "海岸", "山川"]

    private let samples: [(String, String, String)] = [
        ("晨曦山谷", "自然", "mountain.2.fill"),
        ("云端公路", "公路", "road.lanes"),
        ("城市夜色", "城市", "building.2.fill"),
        ("海岸日落", "海岸", "sunset.fill"),
        ("雪山湖泊", "山川", "mountain.2.circle.fill"),
        ("森林秘境", "自然", "tree.fill")
    ]

    private var visibleSamples: [(String, String, String)] {
        if selectedCategory == "全部" { return samples }
        return samples.filter { $0.1 == selectedCategory }
    }

    var body: some View {
        NavigationStack {
            ScrollView(.vertical) {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    categoryPicker
                    if let importedImage {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("刚刚导入").font(.headline)
                            Image(uiImage: importedImage)
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 220)
                                .clipShape(RoundedRectangle(cornerRadius: 18))
                            ShareLink(item: Image(uiImage: importedImage), preview: SharePreview("我的风景壁纸")) {
                                Label("分享 / 保存图片", systemImage: "square.and.arrow.up")
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
                            }
                        }
                    }
                    Text("精选风景").font(.title2.bold())
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                        ForEach(visibleSamples, id: \.0) { item in
                            sampleCard(item)
                        }
                    }
                    carPreview
                    Text("提示：当前版本提供壁纸浏览、导入和车机比例预览。iOS 原厂 CarPlay 不开放第三方应用替换系统桌面背景；车机实际显示能力取决于苹果授权及车辆支持。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.top, 4)
                }
                .padding(16)
            }
            .background(Color(red: 0.035, green: 0.045, blue: 0.065))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        Image(systemName: "plus")
                    }
                }
            }
            .navigationTitle("CarPlay Vision")
            .navigationBarTitleDisplayMode(.inline)
            .onChange(of: selectedPhoto) { _, item in
                Task {
                    guard let data = try? await item?.loadTransferable(type: Data.self),
                          let image = UIImage(data: data) else { return }
                    importedImage = image
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("SCENIC EDITION")
                .font(.caption.weight(.bold))
                .tracking(2)
                .foregroundStyle(.cyan)
            Text("把沿途风景，\n变成你的专属视界。")
                .font(.system(size: 28, weight: .bold, design: .rounded))
            Text("精选风景 · 高清适配 · 横屏预览")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(
            LinearGradient(colors: [Color.blue.opacity(0.38), Color.teal.opacity(0.12), .white.opacity(0.04)],
                           startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 22)
        )
    }

    private var categoryPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(categories, id: \.self) { category in
                    Button {
                        selectedCategory = category
                    } label: {
                        Text(category)
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 15)
                            .padding(.vertical, 9)
                            .background(selectedCategory == category ? Color.cyan : Color.white.opacity(0.09),
                                        in: Capsule())
                            .foregroundStyle(selectedCategory == category ? .black : .white)
                    }
                }
            }
        }
    }

    private func sampleCard(_ item: (String, String, String)) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(LinearGradient(colors: [.blue.opacity(0.55), .indigo.opacity(0.35), .black],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                Image(systemName: item.2)
                    .font(.system(size: 38, weight: .light))
                    .foregroundStyle(.white.opacity(0.9))
                VStack {
                    Spacer()
                    HStack {
                        Text("4K · 横屏适配")
                            .font(.system(size: 10, weight: .bold))
                            .padding(7)
                            .background(.black.opacity(0.45), in: Capsule())
                        Spacer()
                        Button {
                            if favorites.contains(item.0) { favorites.remove(item.0) }
                            else { favorites.insert(item.0) }
                        } label: {
                            Image(systemName: favorites.contains(item.0) ? "heart.fill" : "heart")
                                .foregroundStyle(favorites.contains(item.0) ? .pink : .white)
                                .padding(7)
                                .background(.black.opacity(0.45), in: Circle())
                        }
                    }
                    .padding(9)
                }
            }
            .frame(height: 120)
            Text(item.0).font(.subheadline.weight(.semibold))
            Text(item.1).font(.caption).foregroundStyle(.secondary)
        }
    }

    private var carPreview: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("车机横屏预览").font(.title3.bold())
            ZStack {
                RoundedRectangle(cornerRadius: 18)
                    .fill(LinearGradient(colors: [.indigo, .black, .teal.opacity(0.5)],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                VStack(spacing: 6) {
                    Image(systemName: "mountain.2.fill")
                        .font(.system(size: 34))
                    Text("SCENIC DRIVE")
                        .font(.caption.weight(.bold))
                        .tracking(2)
                    Text("16:9 · 车载画面构图预览")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.7))
                }
            }
            .aspectRatio(16/9, contentMode: .fit)
        }
        .padding(16)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20))
    }
}
