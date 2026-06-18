//
//  UserProgressSnapshot.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct UserProgressSnapshot {
    let profile: UserProfile
    let moduleProgress: [UserModuleProgress]
    let taskProgress: [UserTaskProgress]
}
