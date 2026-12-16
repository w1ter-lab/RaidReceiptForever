local _,R=...
local codes={"enUS","ruRU","deDE","frFR","esES","ptBR"}
R.codes=codes
R.words={}
for _,code in ipairs(codes) do R.words[code]={} end
local data=[=[
run|Run|Заход|Einsatz|Sortie|Banda|Sessão
history|History|История|Verlauf|Historique|Historial|Histórico
plan|Restock|Пополнение|Nachkauf|Réassort|Reponer|Reposição
settings|Settings|Настройки|Optionen|Options|Ajustes|Opções
start|Start|Начать|Start|Démarrer|Iniciar|Iniciar
finish|Finish|Завершить|Beenden|Terminer|Finalizar|Encerrar
resume|Continue|Продолжить|Fortsetzen|Reprendre|Continuar|Continuar
idle|Waiting for a raid|Ожидание рейда|Warte auf Schlachtzug|En attente de raid|Esperando banda|Aguardando raide
active|Recording|Идёт запись|Aufnahme|En cours|Grabando|Gravando
paused|Paused • Continue or finish|Пауза • Продолжить или завершить|Pause • Fortsetzen oder beenden|Pause • Reprendre ou terminer|Pausa • Continuar o finalizar|Pausa • Continuar ou encerrar
partial|Partial|Неполный|Unvollständig|Partielle|Parcial|Parcial
full|Full|Полный|Vollständig|Complète|Completa|Completa
used|Consumed|Использовано|Verbraucht|Consommation|Consumidos|Consumo
repair|Personal repairs|Личный ремонт|Eigene Reparatur|Réparations perso.|Reparación propia|Reparo pessoal
value|Replacement estimate|Оценка пополнения|Ersatzkosten ca.|Réassort estimé|Reposición aprox.|Reposição estimada
unknown|Unconfirmed|Не подтверждено|Unbestätigt|Non confirmé|Sin confirmar|Sem confirmação
noCast|No unique player use signal|Нет однозначного сигнала применения игроком|Kein eindeutiges Nutzungssignal|Utilisation personnelle non établie|Sin señal clara de uso propio|Sem sinal claro de uso pessoal
limited|No reliable unit or charge signal|Нет надёжных данных о штуках или зарядах|Einheiten oder Aufladungen unklar|Unités ou charges incertaines|Unidades o cargas inciertas|Unidades ou cargas incertas
mismatch|Cast and bag counts differ|Число применений и изменение остатка различаются|Nutzung und Bestand weichen ab|Utilisations et stock incohérents|El uso y el inventario no coinciden|Uso e estoque não correspondem
gap|Inventory or connection gap|Перерыв в наблюдении за сумками или соединении|Lücke bei Inventar oder Verbindung|Interruption du suivi ou de la connexion|Interrupción de inventario o conexión|Falha de inventário ou conexão
transfer|Trade, mail, bank, vendor or auction open|Обмен, почта, банк, торговец или аукцион|Handel, Post, Bank, Händler oder Auktion|Échange, courrier, banque, marchand ou enchères|Comercio, correo, banco, vendedor o subasta|Troca, correio, banco, vendedor ou leilão
away|Recording paused|Запись приостановлена|Aufnahme pausiert|Suivi suspendu|Registro en pausa|Registro pausado
copy|Copy|Копировать|Kopieren|Copier|Copiar|Copiar
copyTip|Select text and press Ctrl+C|Выделите текст и нажмите Ctrl+C|Text markieren und Strg+C drücken|Sélectionnez le texte et faites Ctrl+C|Selecciona el texto y pulsa Ctrl+C|Selecione o texto e pressione Ctrl+C
empty|No consumption recorded|Расход пока не зафиксирован|Kein Verbrauch erfasst|Aucune consommation|Sin consumo registrado|Nenhum consumo registrado
manualHint|Use Start to record a manual run.|Нажмите «Начать» для ручной записи.|Mit Start manuell aufzeichnen.|Cliquez sur Démarrer pour lancer le suivi.|Pulsa Iniciar para registrar una sesión.|Clique em Iniciar para gravar uma sessão.
hint|Raids start automatically. Use Start anywhere for a manual run.|Рейды записываются автоматически. Вручную можно начать в любой зоне.|Schlachtzüge starten automatisch. Manueller Start überall möglich.|Suivi automatique en raid. Démarrage manuel possible partout.|Las bandas se registran solas. Puedes iniciar en cualquier zona.|Raides iniciam automaticamente. Inicie manualmente em qualquer lugar.
noHistory|No completed runs match these filters|Нет завершённых заходов по этим фильтрам|Keine passenden abgeschlossenen Einsätze|Aucune sortie terminée pour ces filtres|No hay sesiones terminadas con estos filtros|Nenhuma sessão concluída com estes filtros
noPlan|Finish a full run or set manual targets in Settings|Завершите полный заход или задайте цели в настройках|Einsatz abschließen oder Ziele in den Optionen festlegen|Terminez une sortie complète ou fixez des objectifs dans les options|Completa una sesión o fija objetivos en Ajustes|Conclua uma sessão ou defina metas nas opções
item|Item|Предмет|Gegenstand|Objet|Objeto|Item
cat|Category|Категория|Kategorie|Catégorie|Categoría|Categoria
unit|Unit price|За штуку|Stückpreis|Prix unitaire|Precio unidad|Por unidade
potion|Potion|Зелье|Trank|Potion|Poción|Poção
flask|Flask|Настой|Fläschchen|Flacon|Frasco|Frasco
elixir|Elixir|Эликсир|Elixier|Élixir|Elixir|Elixir
food|Food & drink|Еда и питьё|Verpflegung|Provisions|Comida y bebida|Comida e bebida
bandage|Bandage|Бинты|Verband|Bandage|Venda|Bandagem
other|Other|Прочее|Sonstiges|Autre|Otros|Outros
ammo|Ammo|Боеприпасы|Munition|Munitions|Munición|Munição
reagent|Reagent|Реагент|Reagenz|Composant|Componente|Reagente
charges|Charges|Заряды|Aufladungen|Charges|Cargas|Cargas
manual|Manual|Вручную|Manuell|Manuel|Manual|Manual
auction|Auctionator • age unknown|Auctionator • возраст неизвестен|Auctionator • Alter unbekannt|Auctionator • ancienneté inconnue|Auctionator • antigüedad desconocida|Auctionator • idade desconhecida
missing|No price|Нет цены|Kein Preis|Prix inconnu|Sin precio|Sem preço
priced|Priced %d/%d|С ценой %d/%d|Mit Preis %d/%d|Prix connus %d/%d|Con precio %d/%d|Com preço %d/%d
all|All instances|Все инстансы|Alle Instanzen|Toutes les instances|Todas las estancias|Todas as instâncias
dates|All dates|Все даты|Alle Daten|Toutes les dates|Todas las fechas|Todas as datas
week|Last 7 days|За 7 дней|Letzte 7 Tage|Depuis 7 jours|Últimos 7 días|Últimos 7 dias
month|Last 30 days|За 30 дней|Letzte 30 Tage|Depuis 30 jours|Últimos 30 días|Últimos 30 dias
delete|Delete|Удалить|Löschen|Supprimer|Borrar|Excluir
confirm|Delete this receipt permanently?|Удалить этот чек навсегда?|Beleg endgültig löschen?|Supprimer ce reçu définitivement ?|¿Borrar este recibo para siempre?|Excluir este recibo para sempre?
cancel|Cancel|Отмена|Abbrechen|Annuler|Cancelar|Cancelar
previous|vs previous • %s|к прошлому • %s|zum letzten • %s|écart précédent • %s|vs. anterior • %s|vs. anterior • %s
last|Last full run|Последний полный|Letzter voller Einsatz|Dernière sortie|Última completa|Última completa
mean|Mean of up to 5|Среднее до 5 заходов|Mittel aus bis zu 5|Moyenne sur 5 max.|Media de hasta 5|Média de até 5
reserve|Reserve +%d%%|Запас +%d%%|Reserve +%d%%|Marge +%d%%|Reserva +%d%%|Reserva +%d%%
goal|Target|Цель|Ziel|Cible|Meta|Meta
have|Have|Есть|Tasche|Sac|Tengo|Tenho
bank|Bank|Банк|Bank|Banque|Banco|Banco
take|Take|Взять|Holen|Retirer|Sacar|Retirar
buy|Buy|Докупить|Kaufen|Acheter|Comprar|Comprar
bankHint|Closed bank • stock excluded|Банк закрыт • остаток не вычитается|Bank zu • Bestand nicht abgezogen|Banque fermée • stock exclu|Banco cerrado • saldo excluido|Banco fechado • saldo excluído
never|Not checked|Нет данных|Ungeprüft|Non vérifié|Sin comprobar|Sem dados
language|Language|Язык|Sprache|Langue|Idioma|Idioma
auto|Auto|Авто|Auto|Auto|Auto|Auto
mini|Minimap|Миникарта|Minikarte|Minicarte|Minimapa|Minimapa
raid|Raids|Рейды|Schlachtzüge|Raids|Bandas|Raides
dungeons|Dungeons|Подземелья|Dungeons|Donjons|Mazmorras|Masmorras
on|On|Вкл.|An|Oui|Sí|Sim
off|Off|Выкл.|Aus|Non|No|Não
center|Center|В центр|Mitte|Centrer|Centrar|Centro
limit|History per character|Чеков на персонажа|Belege pro Charakter|Reçus par personnage|Recibos por personaje|Recibos por personagem
helpEmpty|Custom items appear here|Здесь появятся ваши предметы|Eigene Gegenstände erscheinen hier|Vos objets apparaîtront ici|Aquí aparecerán tus objetos|Seus itens aparecerão aqui
input|Item ID or link|ID или ссылка|ID oder Link|ID ou lien|ID o enlace|ID ou link
price|Unit cost in copper|Цена в меди за шт.|Stückpreis in Kupfer|Prix en cuivre / unité|Precio en cobre|Preço em cobre
add|Track|Учитывать|Erfassen|Suivre|Registrar|Registrar
exclude|Exclude|Исключить|Ausschließen|Exclure|Excluir|Ignorar
save|Save|Сохранить|Speichern|Enregistrer|Guardar|Salvar
invalid|Check item ID and whole numbers|Проверьте ID и целые числа|ID und ganze Zahlen prüfen|Vérifiez l’ID et les nombres entiers|Comprueba ID y enteros|Verifique o ID e os números inteiros
help|Enter ID or paste a link. Blank keeps a value, 0 clears it.|Введите ID или вставьте ссылку. Пустое поле сохраняет значение, 0 удаляет.|ID oder Link eingeben. Leer lässt den Wert, 0 entfernt ihn.|ID ou lien. Un champ vide conserve la valeur, 0 la supprime.|ID o enlace. En blanco conserva el valor, 0 lo elimina.|ID ou link. Em branco mantém o valor, 0 remove.
busy|Waiting for bags. Try again.|Ожидание сумок. Повторите действие.|Warte auf Taschen. Erneut versuchen.|Sacs indisponibles. Réessayez.|Esperando bolsas. Reintenta.|Aguardando bolsas. Tente de novo.
saved|Saved|Сохранено|Gespeichert|Enregistré|Guardado|Salvo
partialHint|Tracking started late or was interrupted|Запись началась позже или прерывалась|Später Start oder Unterbrechung|Début tardif ou interruption|Inicio tardío o interrupción|Início tardio ou interrupção
]=]
for line in data:gmatch("[^\r\n]+") do
    local fields={}
    for v in line:gmatch("[^|]+") do fields[#fields+1]=v end
    for i,code in ipairs(codes) do R.words[code][fields[1]]=fields[i+1] end
end
R.formats={stamp="%d.%m.%Y %H:%M",duration="%02d:%02d:%02d",pair="%s  %s",diff="%+d",id="#%d",
    amount="%d / %d",percent="%d%%",line="%s × %d   %s",join="%s • %s",scale="%d%%",zero="—"}
function R.t(key,...)
    local dict=R.words[R.db.language or GetLocale()] or R.words.enUS
    local value=dict[key] or R.formats[key] or R.words.enUS[key] or key
    if select("#",...)>0 then return string.format(value,...) end
    return value
end
R.formats.coins="%dg %ds %dc"
R.words.ruRU.coins="%dз %dс %dм"
R.words.frFR.coins="%do %da %dc"
R.words.deDE.coins="%dg %ds %dk"
R.words.esES.coins="%do %dp %dc"
R.words.ptBR.coins="%do %dp %dc"
