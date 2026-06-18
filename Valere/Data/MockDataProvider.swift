//
//  MockDataProvider.swift
//  Valere
//
//  Created by Miyo Alpízar on 16/06/26.
//

import Foundation

struct MockDataProvider {
    let badges: [Badge]
    let modules: [Module]
    let currentUser: User

    init() {
        let firstBadgeID = UUID()
        let secondBadgeID = UUID()

        badges = [
            Badge(
                id: firstBadgeID,
                title: "Primer paso",
                description: "Completaste tu primera misión.",
                systemImageName: "sparkles",
                isUnlocked: true
            ),
            Badge(
                id: secondBadgeID,
                title: "Constancia",
                description: "Mantuviste una racha de 7 días.",
                systemImageName: "flame.fill",
                isUnlocked: true
            ),
            Badge(
                id: UUID(),
                title: "Dominio",
                description: "Completa todos los módulos del MVP.",
                systemImageName: "crown.fill",
                isUnlocked: false
            )
        ]

        modules = [
            Module(
                id: UUID(),
                title: "Claridad",
                subtitle: "Define intención, valores y dirección.",
                progress: 0.65,
                missions: [
                    Mission(id: UUID(), title: "Intención diaria", description: "Escribe una intención concreta para hoy.", isCompleted: true, points: 20),
                    Mission(id: UUID(), title: "Mapa de valores", description: "Elige tres valores que quieres practicar esta semana.", isCompleted: true, points: 30),
                    Mission(id: UUID(), title: "Decisión pendiente", description: "Nombra una decisión que has estado postergando.", isCompleted: false, points: 25)
                ]
            ),
            Module(
                id: UUID(),
                title: "Disciplina",
                subtitle: "Convierte acciones pequeñas en ritmo.",
                progress: 0.35,
                missions: [
                    Mission(id: UUID(), title: "Bloque profundo", description: "Reserva 25 minutos sin interrupciones.", isCompleted: true, points: 25),
                    Mission(id: UUID(), title: "Cierre limpio", description: "Define el primer paso de mañana antes de terminar.", isCompleted: false, points: 20)
                ]
            ),
            Module(
                id: UUID(),
                title: "Resiliencia",
                subtitle: "Entrena respuesta, pausa y recuperación.",
                progress: 0.1,
                missions: [
                    Mission(id: UUID(), title: "Pausa consciente", description: "Respira y registra una reacción que elegiste modular.", isCompleted: false, points: 20),
                    Mission(id: UUID(), title: "Lección del día", description: "Encuentra una señal útil dentro de algo incómodo.", isCompleted: false, points: 30)
                ]
            )
        ]

        currentUser = User(
            id: UUID(),
            name: "Miyo",
            currentLevel: .disciplined,
            completedMissions: 12,
            streakDays: 7,
            earnedBadgeIDs: [firstBadgeID, secondBadgeID]
        )
    }
}
