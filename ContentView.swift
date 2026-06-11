import SwiftUI
import Vision
import PhotosUI
import AVFoundation

struct ContentView: View {

    @State private var photoPicked: PhotosPickerItem?
    @State private var selectedImage: UIImage?
    @State private var detectedText = "Nenhuma foto para analisar"
    let sintetizador = AVSpeechSynthesizer()

    var body: some View {
        ZStack {

            // Background degradê escuro
            LinearGradient(
                colors: [Color(hex: "1a1a2e"), Color(hex: "16213e"), Color(hex: "0f3460")],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {

                // Título
                VStack(spacing: 4) {
                    Text("StudyCast")
                        .font(.largeTitle.bold())
                        .foregroundStyle(.white)
                    Text("Leitor inteligente de textos")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.6))
                }
                .padding(.top)

                // Imagem selecionada
                if let image = selectedImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 200)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .shadow(color: .black.opacity(0.5), radius: 10, x: 0, y: 5)
                        .padding(.horizontal)
                } else {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.white.opacity(0.05))
                        .frame(height: 200)
                        .overlay(
                            VStack(spacing: 8) {
                                Image(systemName: "photo.on.rectangle")
                                    .font(.system(size: 40))
                                    .foregroundStyle(.white.opacity(0.3))
                                Text("Nenhuma foto selecionada")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.3))
                            }
                        )
                        .padding(.horizontal)
                }

                // Botões de análise
                if selectedImage != nil {
                    HStack(spacing: 12) {
                        Button {
                            analyzeText()
                        } label: {
                            Label("Analisar", systemImage: "doc.text.magnifyingglass")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    LinearGradient(
                                        colors: [Color(hex: "e94560"), Color(hex: "c23152")],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    ),
                                    in: RoundedRectangle(cornerRadius: 14)
                                )
                        }

                        Button {
                            speakText()
                        } label: {
                            Label("Escutar", systemImage: "speaker.wave.2.fill")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    LinearGradient(
                                        colors: [Color(hex: "0f3460"), Color(hex: "533483")],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    ),
                                    in: RoundedRectangle(cornerRadius: 14)
                                )
                        }
                    }
                    .padding(.horizontal)
                }

                // Card do texto detectado
                VStack(alignment: .leading, spacing: 8) {
                    Label("Texto Detectado", systemImage: "text.alignleft")
                        .font(.caption.bold())
                        .foregroundStyle(.white.opacity(0.5))

                    Text(detectedText)
                        .font(.body)
                        .foregroundStyle(.white.opacity(0.9))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding()
                .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal)

                Spacer()

                // Botão galeria
                PhotosPicker(selection: $photoPicked, matching: .images, photoLibrary: .shared()) {
                    Label("Pegar da Galeria", systemImage: "photo.fill")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(
                                colors: [Color(hex: "e94560"), Color(hex: "c23152").opacity(0.7)],
                                startPoint: .leading,
                                endPoint: .trailing
                            ),
                            in: RoundedRectangle(cornerRadius: 14)
                        )
                }
                .padding(.horizontal)
                .padding(.bottom)
                .onChange(of: photoPicked) { oldValue, newValue in
                    if let newPhoto = newValue {
                        Task {
                            if let data = try? await newPhoto.loadTransferable(type: Data.self),
                               let image = UIImage(data: data) {
                                selectedImage = image
                                detectedText = "Pronto para analisar"
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Analisar Texto

    func analyzeText() {
        guard let selectedImage,
              let cgImage = selectedImage.cgImage else { return }

        let request = RecognizeTextRequest()

        Task {
            let result = try? await request.perform(on: cgImage)
            let texto = result?.map { $0.topCandidates(1).first?.string ?? "" }.joined(separator: " ")
            DispatchQueue.main.async {
                detectedText = texto ?? "Nenhum texto encontrado"
            }
        }
    }

    // MARK: - Escutar Texto

    func speakText() {
        let enunciado = AVSpeechUtterance(string: detectedText)
        enunciado.voice = AVSpeechSynthesisVoice(language: "pt-BR")
        enunciado.rate = 0.3
        sintetizador.speak(enunciado)
    }
}

// MARK: - Color Hex

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8) & 0xFF) / 255
        let b = Double(int & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}

#Preview {
    ContentView()
}
