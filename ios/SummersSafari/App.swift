import SwiftUI

@main
struct SummersSafariApp: App {
    var body: some Scene { 
        WindowGroup {
            #if DEBUG
            // Open one page directly: launch with -lesson 0 -page 3
            if let i = UserDefaults.standard.string(forKey: "lesson").flatMap(Int.init) {
                LessonView(lesson: Library.lessons[i], startAt: UserDefaults.standard.integer(forKey: "page")) { _ in }
            } else { HomeView() }
            #else
            HomeView()
            #endif
        }
    }
}
