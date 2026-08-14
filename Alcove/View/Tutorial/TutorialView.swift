import AVKit
import SceneKit
import SwiftUI

struct TutorialView: View {
    var onComplete: () -> Void = {}
    @State private var currentPage = 0
    @State private var showPaywall = false
    @State private var agreedToTerms = false

    private let pages: [TutorialPage] = [
        TutorialPage(
            imageName: "TutorialFirst",
            title: String(localized: "Anthologyへようこそ"),
            subtitle: String(localized: "Anthologyはお気に入りの記事やコンテンツを美しくブックマークできるアプリです")
        ),
        TutorialPage(
            imageName: "tutorial_2",
            title: String(localized: "美しいサムネイルを設定"),
            subtitle: String(localized: "リンク先のサムネイル、サムネイルのブラー画像、またはプリセットされたデザインからえらぶことができます")
        ),
        TutorialPage(
            imageName: "TutorialCategory",
            title: String(localized: "カテゴリで整理"),
            subtitle: String(localized: "カテゴリを作成してブックマークを整理しましょう")
        ),
        TutorialPage(
            imageName: "tutorial_4",
            title: String(localized: "Anthology Pro"),
            subtitle: String(localized: "Anthology Proにアップグレードするとさまざまな追加機能ができます")
        ),
        TutorialPage(
            imageName: "tutorial_5",
            title: String(localized: "アートのようなブックマーク体験を"),
            subtitle: nil
        ),
    ]

    var body: some View {
        ZStack {
            Color(UIColor.systemGray5).ignoresSafeArea(edges: .top)
            Color.appBackground.ignoresSafeArea(edges: .bottom)

            VStack(spacing: 0) {
                TabView(selection: $currentPage) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                        tutorialPageView(page: page, index: index)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .indexViewStyle(.page(backgroundDisplayMode: .always))
            }
            .ignoresSafeArea(edges: .top)
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
        .task { await preloadCardImages() }
    }

    @ViewBuilder
    private func tutorialPageView(page: TutorialPage, index: Int) -> some View {
        VStack(spacing: 0) {
            // Image area — 52% of screen
            if index == 1 {
                // P2: Static thumbnail image
                GeometryReader { geo in
                    ZStack {
                        Color(UIColor.systemGray5)

                        // 左上の緑色の放射状グロー
                        RadialGradient(
                            gradient: Gradient(stops: [
                                .init(color: Color.green.opacity(0.55), location: 0.0),
                                .init(color: Color.green.opacity(0.32), location: 0.35),
                                .init(color: Color.green.opacity(0.12), location: 0.65),
                                .init(color: Color.green.opacity(0.0),  location: 1.0),
                            ]),
                            center: .init(x: 0.2, y: 0.2),
                            startRadius: 0,
                            endRadius: 220
                        )
                        .blur(radius: 30)

                        // 下やや右の紫色の放射状グロー
                        RadialGradient(
                            gradient: Gradient(stops: [
                                .init(color: Color.purple.opacity(0.55), location: 0.0),
                                .init(color: Color.purple.opacity(0.32), location: 0.35),
                                .init(color: Color.purple.opacity(0.12), location: 0.65),
                                .init(color: Color.purple.opacity(0.0),  location: 1.0),
                            ]),
                            center: .init(x: 0.6, y: 0.85),
                            startRadius: 0,
                            endRadius: 200
                        )
                        .blur(radius: 30)

                        Image("TutorialThumbnail")
                            .resizable()
                            .scaledToFit()
                            .frame(width: geo.size.width, height: geo.size.height)
                            .scaleEffect(1.4)
                            .offset(x:0, y: 20)
                    }
                }
                .frame(height: UIScreen.main.bounds.height * 0.60)
                .clipped()
            } else if index == 3 {
                // P4: Pro card showcase with tilting animation
                ProCardShowcase()
                    .frame(height: UIScreen.main.bounds.height * 0.60)
                    .background(Color(UIColor.systemGray5))
            } else if index == 4 {
                // P5: Floating card collage
                CardCollageView()
                    .frame(height: UIScreen.main.bounds.height * 0.60)
                    .background(Color(UIColor.systemGray5))
            } else {
                GeometryReader { geo in
                    ZStack {
                        Color(UIColor.systemGray5)
                        if index == 0 {
                            // P1: Looping demo video
                            TutorialVideoView()
                                .frame(width: geo.size.width, height: geo.size.height)
                                .clipped()
                        } else if index == 2 {
                            // P3: 上部から表示（少し下に余白を持たせる）
                            Image(page.imageName)
                                .resizable()
                                .scaledToFill()
                                .shadow(color: .black.opacity(0.3), radius: 12, x: 0, y: 6)
                                .frame(width: geo.size.width, height: geo.size.height, alignment: .top)
                                .scaleEffect(0.92)
                                .offset(y: -12)
                                .clipped()
                        } else {
                            Image(page.imageName)
                                .resizable()
                                .scaledToFill()
                                .frame(width: geo.size.width, height: geo.size.height)
                                .clipped()
                        }
                    }
                }
                .frame(height: UIScreen.main.bounds.height * 0.60)
                .clipped()
            }

            // Message area — remaining
            VStack(spacing: 0) {
                Text(page.title)
                    .font(.title.bold())
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 32)
                    .padding(.top, 32)

                if let subtitle = page.subtitle {
                    Text(subtitle)
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 32)
                        .padding(.top, 12)
                }

                Spacer()

                // Page-specific buttons
                if index == 3 {
                    tutorialButton("Anthology Pro を見る") {
                        showPaywall = true
                    }
                    .padding(.bottom, 60)
                } else if index == 4 {
                    termsAgreementView
                        .padding(.horizontal, 32)
                        .padding(.bottom, 16)

                    tutorialButton("始める", isEnabled: agreedToTerms) {
                        onComplete()
                    }
                    .padding(.bottom, 60)
                }
            }
        }
        .ignoresSafeArea(edges: .top)
    }

    private func tutorialButton(_ title: LocalizedStringKey, isEnabled: Bool = true, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .foregroundStyle(isEnabled ? Color.white : Color(UIColor.systemGray))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background {
                    if isEnabled {
                        Color.themeAccentGradient
                    } else {
                        Color(UIColor.systemGray4)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .disabled(!isEnabled)
        .padding(.horizontal, 32)
    }

    private var termsAgreementView: some View {
        HStack(alignment: .center, spacing: 10) {
            Button {
                agreedToTerms.toggle()
            } label: {
                Image(systemName: agreedToTerms ? "checkmark.square.fill" : "square")
                    .font(.title3)
                    .foregroundStyle(agreedToTerms ? Color.accentColor : Color.secondary)
            }
            .buttonStyle(.plain)

            Text(try! AttributedString(
                markdown: String(localized: "I agree to the [Terms of Use](https://anthology-68c49.web.app/terms-of-use/) and [Privacy Policy](https://anthology-68c49.web.app/privacy-policy/)")
            ))
            .font(.footnote)
            .foregroundStyle(.secondary)
            .tint(.accentColor)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// P4/P5で使う画像をバックグラウンドでデコードしておく
    private func preloadCardImages() async {
        let names: [String] =
            FluidImageStyle.allCases.map(\.imageName) +
            GeometricImageStyle.allCases.map(\.imageName) +
            MarbleImageStyle.allCases.map(\.imageName)

        await withTaskGroup(of: Void.self) { group in
            for name in names {
                group.addTask {
                    guard let image = UIImage(named: name) else { return }
                    // CGImageを強制デコードしてキャッシュに乗せる
                    let renderer = UIGraphicsImageRenderer(size: CGSize(width: 1, height: 1))
                    _ = renderer.image { _ in
                        image.draw(in: CGRect(x: 0, y: 0, width: 1, height: 1))
                    }
                }
            }
        }
    }
}

// MARK: - Tutorial Video View (Looping, Lightweight)

private struct TutorialVideoView: View {
    var body: some View {
        GeometryReader { geo in
            LoopingPlayerView()
                .frame(width: geo.size.width, height: geo.size.height * 1.2)
                .clipShape(RoundedRectangle(cornerRadius: 50, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 60, style: .continuous)
                        .stroke(Color.white, lineWidth: 12)
                )
                .shadow(color: .black.opacity(0.3), radius: 12, x: 0, y: 6)
                .scaleEffect(0.78)     // ← 拡大率
                .offset(y: 60)          // ← 上下位置
                .frame(width: geo.size.width, height: geo.size.height)
        }
    }
}

/// AVPlayerLayerを直接使う軽量な動画再生ビュー
private struct LoopingPlayerView: UIViewRepresentable {
    func makeUIView(context: Context) -> LoopingPlayerUIView {
        LoopingPlayerUIView()
    }

    func updateUIView(_ uiView: LoopingPlayerUIView, context: Context) {}
}

private class LoopingPlayerUIView: UIView {
    private var player: AVQueuePlayer?
    private var looper: AVPlayerLooper?

    override class var layerClass: AnyClass { AVPlayerLayer.self }

    private var playerLayer: AVPlayerLayer { layer as! AVPlayerLayer }

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupPlayer()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appDidBecomeActive),
            name: UIApplication.didBecomeActiveNotification,
            object: nil
        )
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    @objc private func appDidBecomeActive() {
        player?.play()
    }

    private func setupPlayer() {
        guard let url = Bundle.main.url(forResource: "TutorialMovie", withExtension: "mp4") else { return }

        let playerItem = AVPlayerItem(url: url)
        let queuePlayer = AVQueuePlayer(playerItem: playerItem)
        queuePlayer.isMuted = true

        self.looper = AVPlayerLooper(player: queuePlayer, templateItem: playerItem)
        self.player = queuePlayer

        playerLayer.player = queuePlayer
        playerLayer.videoGravity = .resizeAspectFill

        queuePlayer.play()
    }
}

// MARK: - Auto-scrolling Gradient Card Carousel

private struct GradientCardCarousel: View {
    @State private var offset: CGFloat = 0
    @State private var timer: Timer?

    // All gradient styles to display
    private let styles: [BlurGradientStyle] = BlurGradientStyle.allCases
    private let cardWidth: CGFloat = 120
    private let cardHeight: CGFloat = 170
    private let cardSpacing: CGFloat = 12
    private let scrollSpeed: CGFloat = 0.4 // points per frame

    /// Total width of one full set of cards
    private var setWidth: CGFloat {
        CGFloat(styles.count) * (cardWidth + cardSpacing)
    }

    var body: some View {
        GeometryReader { geo in
            let rows = createRows(containerHeight: geo.size.height)
            VStack(spacing: 16) {
                ForEach(Array(rows.enumerated()), id: \.offset) { rowIndex, rowStyles in
                    cardRow(styles: rowStyles, rowIndex: rowIndex, containerWidth: geo.size.width)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .clipped()
        .onAppear { startScrolling() }
        .onDisappear { stopScrolling() }
    }

    private func createRows(containerHeight: CGFloat) -> [[BlurGradientStyle]] {
        // 2 rows with different style orders
        let row1 = Array(styles)
        let row2 = Array(styles.reversed())
        return [row1, row2]
    }

    private func cardRow(styles: [BlurGradientStyle], rowIndex: Int, containerWidth: CGFloat) -> some View {
        let direction: CGFloat = rowIndex.isMultiple(of: 2) ? -1 : 1
        let rowSetWidth = CGFloat(styles.count) * (cardWidth + cardSpacing)
        // Duplicate cards 3x to ensure seamless looping
        let allStyles = styles + styles + styles

        return HStack(spacing: cardSpacing) {
            ForEach(Array(allStyles.enumerated()), id: \.offset) { _, style in
                style.cardView(title: "", domain: "", size: .small)
                    .frame(width: cardWidth, height: cardHeight)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .shadow(color: .black.opacity(0.15), radius: 4, x: 1, y: 2)
            }
        }
        .offset(x: offset * direction - rowSetWidth)
        .frame(height: cardHeight)
    }

    private func startScrolling() {
        let displayLink = Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { _ in
            offset += scrollSpeed
            if offset >= setWidth {
                offset -= setWidth
            }
        }
        RunLoop.main.add(displayLink, forMode: .common)
        timer = displayLink
    }

    private func stopScrolling() {
        timer?.invalidate()
        timer = nil
    }
}

// MARK: - Pro Card Showcase (3-column vertical scroll)

private struct ProCardShowcase: View {
    @State private var offset: CGFloat = 0
    @State private var timer: Timer?

    private let cardWidth: CGFloat = 100
    private let cardHeight: CGFloat = 142
    private let cardSpacing: CGFloat = 12
    private let scrollSpeed: CGFloat = 0.4

    /// Cards in 3 columns — mix of Fluid, Geometric, and Marble styles
    private let columns: [[AnyCardStyle]] = {
        let fluid = FluidImageStyle.allCases.map { AnyCardStyle.fluid($0) }
        let geo = GeometricImageStyle.allCases.map { AnyCardStyle.geometric($0) }
        let marble = MarbleImageStyle.allCases.map { AnyCardStyle.marble($0) }
        // Interleave for visual variety per column
        return [
            [fluid[0], geo[0], marble[0], fluid[3], geo[3]],
            [geo[1], fluid[1], marble[2], geo[4], fluid[4]],
            [fluid[2], geo[2], marble[4], marble[1], geo[1]],
        ]
    }()

    /// Height of one full set of cards in a column
    private var setHeight: CGFloat {
        // Use max column count (5)
        CGFloat(5) * (cardHeight + cardSpacing)
    }

    var body: some View {
        GeometryReader { _ in
            HStack(spacing: 16) {
                ForEach(Array(columns.enumerated()), id: \.offset) { colIndex, styles in
                    cardColumn(styles: styles, colIndex: colIndex)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .clipped()
        .onAppear { startScrolling() }
        .onDisappear { stopScrolling() }
    }

    private func cardColumn(styles: [AnyCardStyle], colIndex: Int) -> some View {
        let direction: CGFloat = colIndex.isMultiple(of: 2) ? -1 : 1
        // Triplicate for seamless looping
        let allStyles = styles + styles + styles

        return VStack(spacing: cardSpacing) {
            ForEach(Array(allStyles.enumerated()), id: \.offset) { _, style in
                style.cardView(size: .small)
                    .frame(width: cardWidth, height: cardHeight)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .shadow(color: .black.opacity(0.15), radius: 4, x: 1, y: 2)
            }
        }
        .offset(y: offset * direction - setHeight)
    }

    private func startScrolling() {
        let displayLink = Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { _ in
            offset += scrollSpeed
            if offset >= setHeight {
                offset -= setHeight
            }
        }
        RunLoop.main.add(displayLink, forMode: .common)
        timer = displayLink
    }

    private func stopScrolling() {
        timer?.invalidate()
        timer = nil
    }
}

/// Wrapper to unify Fluid, Geometric, BlurGradient, and Marble styles
private enum AnyCardStyle {
    case fluid(FluidImageStyle)
    case geometric(GeometricImageStyle)
    case gradient(BlurGradientStyle)
    case marble(MarbleImageStyle)

    @ViewBuilder
    func cardView(size: BookCardSize) -> some View {
        switch self {
        case .fluid(let s):
            s.cardView(title: "", domain: "", size: size)
        case .geometric(let s):
            s.cardView(title: "", domain: "", size: size)
        case .gradient(let s):
            s.cardView(title: "", domain: "", size: size)
        case .marble(let s):
            s.cardView(title: "", domain: "", size: size)
        }
    }
}

// MARK: - Card Collage (P5)

private struct CardCollageView: View {
    @State private var phase: Double = 0

    private let cardWidth: CGFloat = 80
    private let cardHeight: CGFloat = 114
    private let iconSize: CGFloat = 110

    /// カードスタイルのプール（リングに敷き詰めるために重複利用）
    private let stylePool: [AnyCardStyle] = {
        let fluid = FluidImageStyle.allCases.map { AnyCardStyle.fluid($0) }
        let geo = GeometricImageStyle.allCases.map { AnyCardStyle.geometric($0) }
        let marble = MarbleImageStyle.allCases.map { AnyCardStyle.marble($0) }
        let gradient = BlurGradientStyle.allCases.map { AnyCardStyle.gradient($0) }
        // 色味が均等に分散するように交互に混ぜる
        var mixed: [AnyCardStyle] = []
        let groups = [fluid, gradient, marble, geo]
        let maxCount = groups.map(\.count).max() ?? 0
        for i in 0..<maxCount {
            for g in groups where i < g.count { mixed.append(g[i]) }
        }
        return mixed
    }()

    private let innerCount = 8
    private let outerCount = 14

    var body: some View {
        GeometryReader { geo in
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2 + 20)
            let innerRadius = min(geo.size.width, geo.size.height) * 0.28
            let outerRadius = min(geo.size.width, geo.size.height) * 0.48

            ZStack {
                // 外周リング（先に配置 → 内周・アイコンが手前）
                ring(count: outerCount,
                     radius: outerRadius,
                     center: center,
                     angleOffset: .pi / Double(outerCount), // 内周とずらす
                     scale: 0.95,
                     floatAmplitude: 6,
                     indexOffset: innerCount)

                // 内周リング
                ring(count: innerCount,
                     radius: innerRadius,
                     center: center,
                     angleOffset: 0,
                     scale: 0.85,
                     floatAmplitude: 5,
                     indexOffset: 0)

                // 中央のAppIcon
                Image("AppIconTexture")
                    .resizable()
                    .scaledToFill()
                    .frame(width: iconSize, height: iconSize)
                    .clipShape(RoundedRectangle(cornerRadius: iconSize * 0.2237, style: .continuous))
                    .shadow(color: .black.opacity(0.28), radius: 14, x: 0, y: 8)
                    .position(x: center.x, y: center.y + sin(phase) * 4)
            }
        }
        .clipped()
        .onAppear {
            withAnimation(.linear(duration: 5.0).repeatForever(autoreverses: false)) {
                phase = .pi * 2
            }
        }
    }

    @ViewBuilder
    private func ring(count: Int,
                      radius: CGFloat,
                      center: CGPoint,
                      angleOffset: Double,
                      scale: CGFloat,
                      floatAmplitude: CGFloat,
                      indexOffset: Int) -> some View {
        ForEach(0..<count, id: \.self) { i in
            let angle = Double(i) / Double(count) * 2 * .pi + angleOffset
            let style = stylePool[(i + indexOffset) % stylePool.count]
            let floatPhase = Double(i) * 0.7 + Double(indexOffset) * 0.3

            style.cardView(size: .small)
                .frame(width: cardWidth, height: cardHeight)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .shadow(color: .black.opacity(0.22), radius: 7, x: 1, y: 4)
                .scaleEffect(scale)
                // カードが中心を向くように回転（+90°で上辺が外向き）
                .rotationEffect(.radians(angle + .pi / 2))
                .position(
                    x: center.x + CGFloat(cos(angle)) * radius,
                    y: center.y + CGFloat(sin(angle)) * radius + sin(phase + floatPhase) * floatAmplitude
                )
        }
    }
}

// MARK: - Extruded App Icon (SceneKit)

private struct ExtrudedIconView: UIViewRepresentable {
    func makeUIView(context: Context) -> SCNView {
        let scnView = SCNView()
        scnView.backgroundColor = .clear
        scnView.antialiasingMode = .multisampling4X
        scnView.scene = makeScene()
        scnView.allowsCameraControl = false
        return scnView
    }

    private func makeScene() -> SCNScene {
        let scene = SCNScene()
        scene.background.contents = UIColor.clear

        // Camera
        let cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        cameraNode.position = SCNVector3(0, 0, 3.2)
        scene.rootNode.addChildNode(cameraNode)

        // Directional light (front-top-right)
        let dirLight = SCNNode()
        dirLight.light = SCNLight()
        dirLight.light?.type = .directional
        dirLight.light?.intensity = 900
        dirLight.eulerAngles = SCNVector3(-0.4, 0.5, 0)
        scene.rootNode.addChildNode(dirLight)

        // Fill light from left so sides stay visible
        let fillLight = SCNNode()
        fillLight.light = SCNLight()
        fillLight.light?.type = .directional
        fillLight.light?.intensity = 350
        fillLight.eulerAngles = SCNVector3(0, -1.2, 0)
        scene.rootNode.addChildNode(fillLight)

        // Ambient so nothing goes pure black
        let ambientLight = SCNNode()
        ambientLight.light = SCNLight()
        ambientLight.light?.type = .ambient
        ambientLight.light?.intensity = 300
        scene.rootNode.addChildNode(ambientLight)

        // Box: depth 0.22, chamferRadius 0.04 (subtle edge bevel only).
        // chamferRadius must be << length/2 so side faces are not eaten by the chamfer.
        // iOS squircle roundness is applied to the texture image itself (see makeSquircleIcon).
        let box = SCNBox(width: 1.0, height: 1.0, length: 0.22, chamferRadius: 0.04)

        let iconImage = makeSquircleIcon()

        // Front face (+Z)
        let frontMat = SCNMaterial()
        frontMat.diffuse.contents = iconImage
        frontMat.lightingModel = .phong
        frontMat.specular.contents = UIColor(white: 0.4, alpha: 1)

        // Back face (-Z)
        let backMat = SCNMaterial()
        backMat.diffuse.contents = iconImage
        backMat.lightingModel = .phong

        // Side faces: dark purple matching the icon palette
        let sideMat = SCNMaterial()
        sideMat.diffuse.contents = UIColor(red: 0.18, green: 0.10, blue: 0.30, alpha: 1)
        sideMat.lightingModel = .phong
        sideMat.specular.contents = UIColor(white: 0.3, alpha: 1)

        // SCNBox element order: front(+Z), right(+X), back(-Z), left(-X), top(+Y), bottom(-Y)
        box.materials = [frontMat, sideMat, backMat, sideMat, sideMat, sideMat]

        let iconNode = SCNNode(geometry: box)
        // Start slightly tilted so both front and side are immediately visible
        iconNode.eulerAngles = SCNVector3(0.08, 0.28, 0)
        scene.rootNode.addChildNode(iconNode)

        // Widget-preview wobble: Y swings wide enough to reveal side faces
        let wobbleY = CABasicAnimation(keyPath: "eulerAngles.y")
        wobbleY.fromValue = Float(-0.52)   // ≈ -30°
        wobbleY.toValue   = Float(0.52)    // ≈ +30°
        wobbleY.duration  = 3.5
        wobbleY.autoreverses = true
        wobbleY.repeatCount  = .infinity
        wobbleY.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)

        let wobbleX = CABasicAnimation(keyPath: "eulerAngles.x")
        wobbleX.fromValue = Float(-0.14)
        wobbleX.toValue   = Float(0.14)
        wobbleX.duration  = 5.0
        wobbleX.autoreverses = true
        wobbleX.repeatCount  = .infinity
        wobbleX.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)

        iconNode.addAnimation(wobbleY, forKey: "wobbleY")
        iconNode.addAnimation(wobbleX, forKey: "wobbleX")

        return scene
    }

    /// Applies an iOS-style squircle mask to the raw icon image so the texture
    /// has rounded corners matching the home screen appearance.
    private func makeSquircleIcon() -> UIImage? {
        guard let raw = UIImage(named: "AppIconTexture") else { return nil }
        let size = CGSize(width: 512, height: 512)
        // iOS squircle corner radius ≈ 22.37% of side length
        let cornerRadius = size.width * 0.2237
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { _ in
            let rect = CGRect(origin: .zero, size: size)
            UIBezierPath(roundedRect: rect, cornerRadius: cornerRadius).addClip()
            raw.draw(in: rect)
        }
    }

    func updateUIView(_ uiView: SCNView, context: Context) {}
}

private struct TutorialPage {
    let imageName: String
    let title: String
    let subtitle: String?
}

#Preview {
    TutorialView()
}