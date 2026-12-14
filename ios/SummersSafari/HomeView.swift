import SwiftUI

struct HomeView: View {
    @AppStorage("finished") private var finished = ""
    @State private var playing: Visit?
    @State private var arrived = false

    var body: some View {
        ZStack {
            SceneView(kind: .savanna)
            ScrollView(showsIndicators: false) { VStack(spacing: 18) {
                Text("Summer's Safari")
                    .font(.system(size: 40, weight: .black, design: .rounded))
                    .foregroundStyle(Color.ink)
                    .minimumScaleFactor(0.7).lineLimit(1)
                    .padding(.top, 12)
                Pip().frame(height: 170)
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 16), GridItem(.flexible())], spacing: 16) {
                    ForEach(Array(Library.lessons.enumerated()), id: \.element.id) { i, lesson in
                        Button { playing = Visit(lesson) } label: { card(lesson) }
                            .buttonStyle(Squish())
                            .offset(x: arrived ? 0 : (i % 2 == 0 ? -500 : 500))
                            .animation(.spring(duration: 0.8, bounce: 0.35).delay(0.12 * Double(min(i, 5))), value: arrived)
                    }
                }
                GrownUpsButton().padding(.top, 8)
            }
            .padding(.horizontal, 20).padding(.bottom, 20) }
        }
        .onAppear { arrived = true }
        .fullScreenCover(item: $playing) { visit in
            LessonView(visit) { done in
                if done, !finished.contains(visit.lesson.id) { finished += visit.lesson.id + " " }
                playing = nil
            }
        }
    }

    private func card(_ lesson: Lesson) -> some View {
        let color = Library.extras[lesson.id]!.color
        return Picture(name: lesson.animal.lowercased())
            .aspectRatio(1, contentMode: .fit)
            .overlay(alignment: .bottomLeading) {
                Text(lesson.animal)
                    .font(.system(size: 23, weight: .heavy, design: .rounded)).foregroundStyle(.white)
                    .lineLimit(1).minimumScaleFactor(0.7)
                    .padding(.horizontal, 14).padding(.vertical, 5)
                    .background(color, in: Capsule()).padding(12)
            }
            .overlay(alignment: .topTrailing) {
                if finished.contains(lesson.id) {
                    Image(systemName: "pawprint.fill").font(.system(size: 24)).foregroundStyle(.white)
                        .padding(10).background(Color(hex: 0x2F9B46), in: Circle()).padding(12)
                        .accessibilityLabel("Played")
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 32))
            .overlay(RoundedRectangle(cornerRadius: 32).strokeBorder(.white, lineWidth: 6))
            .shadow(color: .black.opacity(0.2), radius: 8, y: 5)
            .contentShape(Rectangle())
            .accessibilityElement(children: .combine)
    }
}

struct Squish: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.93 : 1)
            .animation(.spring(duration: 0.25, bounce: 0.5), value: configuration.isPressed)
    }
}
