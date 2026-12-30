import SwiftUI

@main
struct LessonApp: App {
    #if DEBUG
    // -finish works from the map, and the last test may have left the app on Stories.
    init() { if UserDefaults.standard.string(forKey: "finish") != nil { UserDefaults.standard.set("animals", forKey: "subject") } }
    #endif

    var body: some Scene { 
        WindowGroup {
            FitScreen {
                #if DEBUG
                // Open a story: launch with -story 0 -page 3
                if let i = UserDefaults.standard.string(forKey: "story").flatMap(Int.init) {
                    StoryView(story: Story.all[i], startAt: UserDefaults.standard.integer(forKey: "page")) { _ in }
                } else
                // Open one page directly: launch with -lesson 0 -page 3
                // -lesson last opens the newest lesson.
                if let i = UserDefaults.standard.string(forKey: "lesson").flatMap({ $0 == "last" ? Library.lessons.count - 1 : Int($0) }) {
                    let lesson = Library.lessons[i]
                    // Or one game: -lesson 0 -game 5
                    if let g = UserDefaults.standard.string(forKey: "game").flatMap(Int.init) {
                        LessonView(Visit(lesson, games: [GameList.games[lesson.id]![g]]), startAt: 5) { _ in }
                    } else { LessonView(Visit(lesson), startAt: UserDefaults.standard.integer(forKey: "page")) { _ in } }
                } else { HomeView().onAppear { if UserDefaults.standard.bool(forKey: "check") { GameList.check() } } }
                #else
                HomeView()
                #endif
            }
        }
    }
}
