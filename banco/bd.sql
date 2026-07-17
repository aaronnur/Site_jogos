-- tabela de jogos
CREATE TABLE IF NOT EXISTS jogos (
    id SERIAL PRIMARY KEY,
    titulo VARCHAR(255) NOT NULL,
    plataforma VARCHAR(100),
    anoLancamento INT,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- AVALIACAO dos jogos 
CREATE IF NOT EXISTS avaliacoes (
    id SERIAL PRIMARY KEY,
    jogo_id INT REFERENCES jogos(id) ON DELETE CASCADE,
    nota INT CHECK (nota >= 1 AND nota <= 5),
    comentario TEXT ,
    finalizado BOOLEAN DEFAULT false,
    data_avaliacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP 
);

-- Média de notas (para performance)
CREATE TABLE IF NOT EXISTS media_jogos (
    jogo_id INT PRIMARY KEY REFERENCES jogos(id) ON DELETE CASCADE,
    media_nota DECIMAL(3,2) DEFAULT 0,
    total_avaliacoes INT DEFAULT 0
);

-- atualizar média automaticamente
CREATE OR REPLACE FUNCTION atualizar_media_jogo()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO media_jogos (jogo_id, media_nota, total_avaliacoes)
    VALUES (
        NEW.jogo_id,
        (SELECT AVG(nota) FROM avaliacoes WHERE jogo_id = NEW.jogo_id),
        (SELECT COUNT(*) FROM avaliacoes WHERE jogo_id = NEW.jogo_id)
    )
    ON CONFLICT (jogo_id) DO UPDATE
    SET 
        media_nota = EXCLUDED.media_nota,
        total_avaliacoes = EXCLUDED.total_avaliacoes;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger para atualizar média quando houver mudanças
CREATE TRIGGER trigger_atualizar_media
AFTER INSERT OR UPDATE OR DELETE ON avaliacoes
FOR EACH ROW
EXECUTE FUNCTION atualizar_media_jogo();

- Dados de exemplo com avaliações
INSERT INTO jogos (titulo, plataforma, anoLancamento) VALUES 
('Forza Horizon 5', 'Xbox', 2022),
('God of War Ragnarok', 'Playstation 5', 2022),
('Hollow Knight', 'Nintendo Switch', 2018),
('Elden Ring', 'Playstation 5', 2022),
('Stardew Valley', 'PC', 2016);

INSERT INTO avaliacoes (jogo_id, nota, comentario, finalizado) VALUES 
(1, 5, 'Melhor jogo de corrida!', true),
(1, 4, 'Gráficos incríveis mas faltam carros', false),
(2, 5, 'Obra-prima da narrativa', true),
(3, 5, 'Indie perfeito!', true),
(3, 4, 'Difícil mas recompensador', true),
(4, 5, 'Jogo do ano!', true),
(5, 5, 'Viciante e relaxante', true);
