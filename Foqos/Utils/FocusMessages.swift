struct FocusMessages {
  // Collection of inspirational focus messages
  static let messages = [
    "Uma coisa de cada vez",
    "Sua atenção é preciosa",
    "Esteja onde seus pés estão",
    "Este momento é seu",
    "Um passo pequeno já conta",
    "O resto pode esperar",
    "Respire e siga",
    "Faça só o que importa agora",
    "Seu tempo, sua escolha",
    "O silêncio também rende",
    "Cada minuto de foco soma",
    "Você decidiu estar aqui",
    "Progresso, não perfeição",
    "Atenção é um jeito de cuidar de si",
    "Menos tela, mais presença",
    "Fique no que começou",
    "Cuide da sua atenção",
    "Boas ideias precisam de espaço",
    "Hoje, um pouco mais presente",
    "O mundo lá fora continua bonito",
    "Dê uma trégua à sua cabeça",
    "Uma pausa do celular, um tempo para você",
    "Você vira aquilo em que presta atenção",
    "Devagar também se chega",
    "O que é importante não vibra no bolso",
    "Termine isto. Depois, o próximo.",
    "Foco é um músculo, e você está treinando",
    "Uma hora inteira vale mais que dez pela metade",
    "Nada para rolar, muito para viver",
    "Olhe em volta por um instante",
  ]

  // Get a random message from the collection
  static func getRandomMessage() -> String {
    return messages.randomElement() ?? "Uma coisa de cada vez"
  }
}
