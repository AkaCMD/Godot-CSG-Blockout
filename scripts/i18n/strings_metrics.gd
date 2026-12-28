@tool
extends RefCounted
## Strings for the level-design metrics layer (dimensions, player reference,
## jump checks, validation, semantic tags).

const STRINGS: Dictionary = {
	"CSGPlayerReference3D": {
		"zh": "角色参照", "en": "Player Reference", "ja": "プレイヤー基準", "ko": "플레이어 기준",
		"es": "Referencia de jugador", "pt": "Referência do jogador", "ru": "Эталон игрока",
	},
	"DIMENSIONS": {
		"zh": "尺寸", "en": "Size", "ja": "寸法", "ko": "치수",
		"es": "Medidas", "pt": "Medidas", "ru": "Размеры",
	},
	"SHOW_DIMENSIONS": {
		"zh": "显示尺寸标注", "en": "Show Dimensions", "ja": "寸法を表示", "ko": "치수 표시",
		"es": "Mostrar dimensiones", "pt": "Mostrar dimensões", "ru": "Показывать размеры",
	},
	"DIMENSIONS_INVALID": {
		"zh": "请输入有限的正数", "en": "Enter a finite positive number", "ja": "有限の正の数を入力してください", "ko": "유한한 양수를 입력하세요",
		"es": "Introduce un número positivo finito", "pt": "Insira um número positivo finito", "ru": "Введите конечное положительное число",
	},
	"DIMENSIONS_TOOLTIP": {
		"zh": "在视口里标出选中图元的宽 × 高 × 深（米）", "en": "Label width × height × depth (meters) of the selected shapes in the viewport",
		"ja": "選択したシェイプの幅×高さ×奥行き（m）をビューポートに表示", "ko": "선택한 도형의 너비 × 높이 × 깊이(m)를 뷰포트에 표시",
		"es": "Muestra ancho × alto × fondo (metros) de las formas seleccionadas en el viewport", "pt": "Mostra largura × altura × profundidade (metros) das formas selecionadas na viewport",
		"ru": "Подписывать ширину × высоту × глубину (м) выбранных фигур во вьюпорте",
	},
	"PLAYER_REF_TOOLTIP": {
		"zh": "添加角色参照：胶囊体、蹲伏高度、可跳上的高度、冲刺跳跃弧线和最大坡度", "en": "Add a player reference: capsule, crouch height, jump-onto height, sprint-jump arc and max slope",
		"ja": "プレイヤー基準を追加：カプセル、しゃがみ高さ、飛び乗れる高さ、ダッシュジャンプ軌道、最大坂度", "ko": "플레이어 기준 추가: 캡슐, 웅크리기 높이, 점프로 오를 수 있는 높이, 대시 점프 궤적, 최대 경사",
		"es": "Añadir referencia de jugador: cápsula, altura agachado, altura de salto, arco de salto con carrera y pendiente máxima", "pt": "Adicionar referência do jogador: cápsula, altura agachado, altura de pulo, arco do pulo correndo e inclinação máxima",
		"ru": "Добавить эталон игрока: капсула, высота приседа, высота запрыгивания, дуга прыжка с разбега и максимальный уклон",
	},
	"CHECK_JUMP_MENU": {
		"zh": "检查两个选中物体之间能否跳过", "en": "Check Jump Between Two Selected", "ja": "選択した 2 つの間を跳べるか確認", "ko": "선택한 두 물체 사이 점프 가능 여부 확인",
		"es": "Comprobar salto entre los dos seleccionados", "pt": "Verificar pulo entre os dois selecionados", "ru": "Проверить прыжок между двумя выбранными",
	},
	"CHECK_JUMP_ACTION": {
		"zh": "跳跃检查", "en": "Jump Check", "ja": "ジャンプ確認", "ko": "점프 확인",
		"es": "Comprobación de salto", "pt": "Verificação de pulo", "ru": "Проверка прыжка",
	},
	"WARN_SELECT_TWO": {
		"zh": "请恰好选中两个物体", "en": "Select exactly two objects", "ja": "ちょうど 2 つのオブジェクトを選択してください", "ko": "물체를 정확히 두 개 선택하세요",
		"es": "Selecciona exactamente dos objetos", "pt": "Selecione exatamente dois objetos", "ru": "Выберите ровно два объекта",
	},
	"JUMP_RESULT_OK": {
		"zh": "间距 %s m，高差 %s m：跳得过去", "en": "Gap %s m, rise %s m: jumpable", "ja": "間隔 %s m、高低差 %s m：跳べる", "ko": "간격 %s m, 높이 차 %s m: 점프 가능",
		"es": "Separación %s m, desnivel %s m: se puede saltar", "pt": "Vão %s m, desnível %s m: dá para pular", "ru": "Зазор %s м, подъём %s м: допрыгнуть можно",
	},
	"JUMP_RESULT_FAIL": {
		"zh": "间距 %s m，高差 %s m：跳不过去", "en": "Gap %s m, rise %s m: not jumpable", "ja": "間隔 %s m、高低差 %s m：跳べない", "ko": "간격 %s m, 높이 차 %s m: 점프 불가",
		"es": "Separación %s m, desnivel %s m: no se puede saltar", "pt": "Vão %s m, desnível %s m: não dá para pular", "ru": "Зазор %s м, подъём %s м: не допрыгнуть",
	},
	"CHECKS_TAB": {
		"zh": "检查", "en": "Checks", "ja": "チェック", "ko": "검사",
		"es": "Comprobaciones", "pt": "Verificações", "ru": "Проверки",
	},
	"RUN_CHECKS": {
		"zh": "运行检查", "en": "Run Checks", "ja": "チェック実行", "ko": "검사 실행",
		"es": "Comprobar", "pt": "Verificar", "ru": "Проверить",
	},
	"CLEAR_CHECKS": {
		"zh": "清除", "en": "Clear", "ja": "クリア", "ko": "지우기",
		"es": "Limpiar", "pt": "Limpar", "ru": "Очистить",
	},
	"CHECKS_NOT_RUN": {
		"zh": "尚未运行检查", "en": "Checks have not run", "ja": "チェックは未実行です", "ko": "아직 검사를 실행하지 않았습니다",
		"es": "Aún no se han ejecutado las comprobaciones", "pt": "As verificações ainda não foram executadas", "ru": "Проверки ещё не запускались",
	},
	"CHECKS_CLEARED": {
		"zh": "检查结果已清除", "en": "Check results cleared", "ja": "チェック結果をクリアしました", "ko": "검사 결과를 지웠습니다",
		"es": "Se borraron los resultados", "pt": "Resultados das verificações limpos", "ru": "Результаты проверок очищены",
	},
	"CHECKS_SCENE_CHANGED": {
		"zh": "场景已切换，请运行检查", "en": "Scene changed. Run checks.", "ja": "シーンが切り替わりました。チェックを実行してください。", "ko": "씬이 바뀌었습니다. 검사를 실행하세요.",
		"es": "La escena cambió. Ejecuta las comprobaciones.", "pt": "A cena mudou. Execute as verificações.", "ru": "Сцена сменилась. Запустите проверку.",
	},
	"CHECKS_NO_SCENE": {
		"zh": "没有打开的场景可检查", "en": "No open scene to check", "ja": "チェックするシーンが開かれていません", "ko": "검사할 열린 씬이 없습니다",
		"es": "No hay ninguna escena abierta para comprobar", "pt": "Nenhuma cena aberta para verificar", "ru": "Нет открытой сцены для проверки",
	},
	"CHECKS_NO_GEOMETRY": {
		"zh": "没有可检查的白盒几何体", "en": "No checkable blockout geometry", "ja": "チェックできるブロックアウト形状がありません", "ko": "검사할 수 있는 블록아웃 지오메트리가 없습니다",
		"es": "No hay geometría de blockout que se pueda comprobar", "pt": "Não há geometria de blockout que possa ser verificada", "ru": "Нет геометрии блокаута, доступной для проверки",
	},
	"CHECKS_UNAVAILABLE": {
		"zh": "无法检查场景几何体", "en": "Could not scan the scene geometry", "ja": "シーンの形状をスキャンできませんでした", "ko": "씬의 지오메트리를 검사할 수 없습니다",
		"es": "No se pudo analizar la geometría de la escena", "pt": "Não foi possível analisar a geometria da cena", "ru": "Не удалось проверить геометрию сцены",
	},
	"CHECKS_NONE": {
		"zh": "没有发现问题", "en": "No issues found", "ja": "問題は見つかりませんでした", "ko": "문제가 없습니다",
		"es": "No se encontraron problemas", "pt": "Nenhum problema encontrado", "ru": "Проблем не найдено",
	},
	"CHECKS_SUMMARY": {
		"zh": "%d 个问题", "en": "%d issues", "ja": "問題 %d 件", "ko": "문제 %d개",
		"es": "%d problemas", "pt": "%d problemas", "ru": "Проблем: %d",
	},
	"ISSUE_SLOPE": {
		"zh": "坡度 %s°，超过可行走上限 %s°", "en": "Slope %s°, steeper than the walkable %s°", "ja": "勾配 %s°、歩行可能な %s° を超えています", "ko": "경사 %s°, 걸을 수 있는 %s° 초과",
		"es": "Pendiente de %s°, más que los %s° transitables", "pt": "Inclinação de %s°, acima dos %s° caminháveis", "ru": "Уклон %s°, круче допустимых %s°",
	},
	"ISSUE_CEILING_CROUCH": {
		"zh": "天花板只有 %s m，只能蹲着通过", "en": "Ceiling only %s m: crouch only", "ja": "天井が %s m しかなく、しゃがまないと通れない", "ko": "천장이 %s m뿐이라 웅크려야 통과",
		"es": "Techo de solo %s m: solo agachado", "pt": "Teto de apenas %s m: só agachado", "ru": "Потолок всего %s м: только пригнувшись",
	},
	"ISSUE_CEILING_BLOCKED": {
		"zh": "天花板只有 %s m，蹲着也过不去", "en": "Ceiling only %s m: blocked even crouching", "ja": "天井が %s m しかなく、しゃがんでも通れない", "ko": "천장이 %s m뿐이라 웅크려도 통과 불가",
		"es": "Techo de solo %s m: bloqueado incluso agachado", "pt": "Teto de apenas %s m: bloqueado mesmo agachado", "ru": "Потолок всего %s м: не пройти даже пригнувшись",
	},
	"VALIDATE": {
		"zh": "检查", "en": "Check", "ja": "チェック", "ko": "검사",
		"es": "Comprobar", "pt": "Verificar", "ru": "Проверка",
	},
	"VALIDATE_TOOLTIP": {
		"zh": "按角色参数检查关卡：过陡的坡、过低的天花板", "en": "Check the level against the player metrics: slopes too steep, ceilings too low",
		"ja": "プレイヤー設定でレベルを確認：急すぎる坂、低すぎる天井", "ko": "플레이어 설정으로 레벨 검사: 너무 가파른 경사, 너무 낮은 천장",
		"es": "Comprueba el nivel con las métricas del jugador: pendientes demasiado inclinadas, techos demasiado bajos", "pt": "Verifica o nível com as métricas do jogador: rampas íngremes demais, tetos baixos demais",
		"ru": "Проверить уровень по параметрам игрока: слишком крутые уклоны, слишком низкие потолки",
	},
	"TAG_MENU": {
		"zh": "标记为", "en": "Tag As", "ja": "タグ付け", "ko": "태그 지정",
		"es": "Etiquetar como", "pt": "Marcar como", "ru": "Пометить как",
	},
	"TAG_WALL": {
		"zh": "墙", "en": "Wall", "ja": "壁", "ko": "벽",
		"es": "Muro", "pt": "Parede", "ru": "Стена",
	},
	"TAG_FLOOR": {
		"zh": "地面", "en": "Floor", "ja": "床", "ko": "바닥",
		"es": "Suelo", "pt": "Piso", "ru": "Пол",
	},
	"TAG_HAZARD": {
		"zh": "危险区", "en": "Hazard", "ja": "危険エリア", "ko": "위험 구역",
		"es": "Peligro", "pt": "Perigo", "ru": "Опасная зона",
	},
	"TAG_INTERACTIVE": {
		"zh": "可交互", "en": "Interactive", "ja": "インタラクト可能", "ko": "상호작용 가능",
		"es": "Interactivo", "pt": "Interativo", "ru": "Интерактивное",
	},
	"TAG_CLEAR": {
		"zh": "清除标记", "en": "Clear Tag", "ja": "タグを外す", "ko": "태그 지우기",
		"es": "Quitar etiqueta", "pt": "Remover marcação", "ru": "Снять пометку",
	},
	"TAG_ACTION": {
		"zh": "语义标记", "en": "Tag Surfaces", "ja": "サーフェスにタグ付け", "ko": "표면 태그 지정",
		"es": "Etiquetar superficies", "pt": "Marcar superfícies", "ru": "Пометить поверхности",
	},
	"EXPORT_LEGEND": {
		"zh": "导出图例 (SVG)…", "en": "Export Legend (SVG)…", "ja": "凡例を書き出す (SVG)…", "ko": "범례 내보내기 (SVG)…",
		"es": "Exportar leyenda (SVG)…", "pt": "Exportar legenda (SVG)…", "ru": "Экспорт легенды (SVG)…",
	},
	"LEGEND_TITLE": {
		"zh": "白盒图例", "en": "Blockout Legend", "ja": "ブロックアウト凡例", "ko": "블록아웃 범례",
		"es": "Leyenda del blockout", "pt": "Legenda do blockout", "ru": "Легенда блокаута",
	},
	"LEGEND_SAVED": {
		"zh": "图例已保存到 %s", "en": "Legend saved to %s", "ja": "凡例を %s に保存しました", "ko": "범례를 %s에 저장했습니다",
		"es": "Leyenda guardada en %s", "pt": "Legenda salva em %s", "ru": "Легенда сохранена в %s",
	},
	"PLAY_HERE": {
		"zh": "从这里试玩", "en": "Play From Here", "ja": "ここからプレイ", "ko": "여기서 플레이",
		"es": "Jugar desde aquí", "pt": "Jogar daqui", "ru": "Играть отсюда",
	},
	"PLAY_HERE_TOOLTIP": {
		"zh": "从视口中心试玩：在视口中心放置按角色参数行动的测试角色，并运行当前场景",
		"en": "Play from Viewport Center: run the current scene with a test character that starts at the center of the 3D viewport and uses the player metrics",
		"ja": "ビューポート中央からプレイ：プレイヤー設定に従って動くテストキャラクターを 3D ビューポート中央に配置し、現在のシーンを実行",
		"ko": "뷰포트 중앙에서 플레이: 플레이어 설정에 따라 움직이는 테스트 캐릭터를 3D 뷰포트 중앙에 배치하고 현재 씬을 실행",
		"es": "Jugar desde el centro de la vista 3D: ejecuta la escena actual con un personaje de prueba que parte del centro de la vista y usa las métricas del jugador",
		"pt": "Jogar a partir do centro da vista 3D: executa a cena atual com um personagem de teste que começa no centro da vista e usa as métricas do jogador",
		"ru": "Играть из центра 3D-вьюпорта: запустить текущую сцену с тестовым персонажем, который начинает в центре вьюпорта и использует параметры игрока",
	},
	"WARN_PLAY_HERE_SAVE": {
		"zh": "请先保存场景，再从这里试玩", "en": "Save the scene before using Play From Here", "ja": "「ここからプレイ」の前にシーンを保存してください", "ko": "여기서 플레이 전에 씬을 저장하세요",
		"es": "Guarda la escena antes de usar Jugar desde aquí", "pt": "Salve a cena antes de usar Jogar daqui", "ru": "Сохраните сцену перед запуском «Играть отсюда»",
	},
	"PLAY_HERE_HUD": {
		"zh": "WASD 移动 · 空格 跳 · Shift 冲刺 · Ctrl 蹲 · R 回到起点 · Esc 鼠标 · F8 结束",
		"en": "WASD move · Space jump · Shift sprint · Ctrl crouch · R respawn · Esc mouse · F8 stop",
		"ja": "WASD 移動 · Space ジャンプ · Shift ダッシュ · Ctrl しゃがみ · R 開始地点へ · Esc マウス · F8 終了",
		"ko": "WASD 이동 · Space 점프 · Shift 질주 · Ctrl 웅크리기 · R 시작 지점 · Esc 마우스 · F8 종료",
		"es": "WASD mover · Espacio saltar · Mayús correr · Ctrl agacharse · R reaparecer · Esc ratón · F8 parar",
		"pt": "WASD mover · Espaço pular · Shift correr · Ctrl agachar · R voltar ao início · Esc mouse · F8 parar",
		"ru": "WASD ходьба · Пробел прыжок · Shift бег · Ctrl присесть · R к старту · Esc мышь · F8 стоп",
	},
	"PLAY_CAMERA_FIRST": {
		"zh": "第一人称", "en": "First person", "ja": "一人称", "ko": "1인칭",
		"es": "Primera persona", "pt": "Primeira pessoa", "ru": "От первого лица",
	},
	"PLAY_CAMERA_THIRD": {
		"zh": "第三人称", "en": "Third person", "ja": "三人称", "ko": "3인칭",
		"es": "Tercera persona", "pt": "Terceira pessoa", "ru": "От третьего лица",
	},
	"PLAY_CAMERA_CONTROLS": {
		"zh": "V 切换视角 · C 镜头设置", "en": "V switch view · C camera settings",
		"ja": "V 視点切替 · C カメラ設定", "ko": "V 시점 전환 · C 카메라 설정",
		"es": "V cambiar vista · C ajustar cámara", "pt": "V alternar visão · C ajustar câmera",
		"ru": "V сменить вид · C настройки камеры",
	},
	"PLAY_CAMERA_ZOOM": {
		"zh": "滚轮缩放", "en": "Scroll zoom", "ja": "ホイールでズーム", "ko": "휠로 확대/축소",
		"es": "Zoom con la rueda", "pt": "Zoom com a roda", "ru": "Масштаб колёсиком",
	},
	"PLAY_CAMERA_TITLE": {
		"zh": "第三人称镜头", "en": "Third-person camera", "ja": "三人称カメラ", "ko": "3인칭 카메라",
		"es": "Cámara en tercera persona", "pt": "Câmera em terceira pessoa", "ru": "Камера от третьего лица",
	},
	"PLAY_CAMERA_DISTANCE": {
		"zh": "跟随距离", "en": "Follow distance", "ja": "追従距離", "ko": "추적 거리",
		"es": "Distancia de seguimiento", "pt": "Distância de seguimento", "ru": "Дистанция до персонажа",
	},
	"PLAY_CAMERA_HEIGHT": {
		"zh": "高度偏移", "en": "Height offset", "ja": "高さオフセット", "ko": "높이 오프셋",
		"es": "Desplazamiento vertical", "pt": "Deslocamento vertical", "ru": "Смещение по высоте",
	},
	"PLAY_CAMERA_SHOULDER": {
		"zh": "左右肩偏移", "en": "Shoulder offset", "ja": "肩越しの左右オフセット", "ko": "좌우 어깨 오프셋",
		"es": "Desplazamiento lateral", "pt": "Deslocamento lateral", "ru": "Смещение относительно плеча",
	},
	"PLAY_CAMERA_FOV": {
		"zh": "视野角", "en": "Field of view", "ja": "視野角", "ko": "시야각",
		"es": "Campo de visión", "pt": "Campo de visão", "ru": "Угол обзора",
	},
	"PLAY_CAMERA_DONE": {
		"zh": "继续试玩", "en": "Resume", "ja": "プレイを再開", "ko": "플레이 재개",
		"es": "Reanudar", "pt": "Continuar", "ru": "Продолжить",
	},
	"PLAY_HERE_COLLISION_ADDED": {
		"zh": "%d 块白盒没有碰撞，本次试玩已临时补上，场景没改",
		"en": "%d blockout pieces had no collision: added for this run, scene unchanged",
		"ja": "コリジョンのないブロックアウト %d 個に今回だけ追加（シーンは変更なし）",
		"ko": "충돌이 없는 블록아웃 %d개에 이번만 추가 (씬은 그대로)",
		"es": "%d piezas sin colisión: añadida solo para esta partida, la escena no cambia",
		"pt": "%d peças sem colisão: adicionada só nesta execução, a cena não muda",
		"ru": "Без коллизии: %d — добавлена только на этот запуск, сцена не изменена",
	},
}
