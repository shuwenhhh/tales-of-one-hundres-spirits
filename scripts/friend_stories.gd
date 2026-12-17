extends RefCounted

const LANG := preload("res://scripts/lang.gd")

# Append future friends here; use chapter scene paths as stable progress keys.
const ENTRIES := [
	{
		"scene": "res://chapter0.tscn", "name": "Umbrella Spirit", "chapter": "A FOUND UMBRELLA",
		"background": preload("res://assets/chapter0/concepts/old_manor_road_moonlit_v3.png"),
		"portrait": preload("res://assets/chapter0/encounter/spirit.png"), "role": "An old blue umbrella",
		"intro": "Something is knocking inside a trunk outside the shuttered manor.",
		"summary": "Ten raindrops brought back an old familiar sound.",
		"story": "Left in a trunk when the household moved away, the blue umbrella longed to feel rain again. Xiaoyu caught ten drops. Even on sunny days, they would travel together."
	},
	{
		"scene": "res://chapter1.tscn", "name": "Grandmother", "chapter": "SPRING UNSEEN",
		"chapter_title": "ENDLESS THREADS",
		"background": preload("res://assets/chapter1/backgrounds/rain_town_pixel_v1.png"),
		"role": "A silkworm who waited for wings",
		"portrait": preload("res://assets/chapter1/pixel/granny/pose_0.png"),
		"intro": "An old woman sits at a spinning wheel in the rain. She says she is burning, though she has no kettle and the night is cold.",
		"summary": "She made a cocoon to become something new. The silk was taken before she could see the sky. Xiaoyu stayed and listened; at last, Grandmother could hear the rain.",
		"story": "Grandmother was once a silkworm. She made her cocoon believing it was a waiting room for wings. Instead, humans lowered it into boiling water and took its silk. She never saw the sky outside.\n\nLong afterward, the memory of that heat still held her. She sat beside her spinning wheel in the cold rain, asking it to try harder. Her terror became the white silk that lashed around her.\n\nXiaoyu could not undo what had happened or find words that made it fair. She listened anyway. When the silk grew quiet, Grandmother could finally distinguish the rain from the water she remembered. She asked Xiaoyu to remember the others: they had been waiting for wings, too."
	},
	{
		"scene": "res://chapter2.tscn", "name": "Peach Spirit", "chapter": "PEACH BLOSSOM RAIN",
		"background": preload("res://assets/chapter2/peach_garden_pixel_v1.png"),
		"role": "The keeper of an unspoken invitation",
		"portrait": preload("res://assets/chapter2/peach-spirit-idle.png"),
		"intro": "Beside a quiet well, a spirit asks Xiaoyu not to wrinkle the water. Someone's reflection seems to linger beneath the blossoms.",
		"summary": "She waited for lovelier blossoms before speaking. The person she hoped to invite would not return. When the water stirred, Xiaoyu offered to sit beside her for a while.",
		"story": "A visitor once came to the peach garden to read poetry. The spirit watched from behind her tree. Each evening she wanted to ask him to return the following night, and each evening she decided to wait until the blossoms looked lovelier.\n\nHe stopped coming. In the still water she kept his reflection, as though a single ripple might carry him away. She guarded that quiet with flowering branches and wind, unable to say what she had never said aloud.\n\nWhen the water finally stirred, she admitted that this time she could not make him stay. Xiaoyu did not promise to bring him back. She offered to sit in the garden for a while. The spirit asked her name, then wished her a safe journey."
	},
	{
		"scene": "res://chapter3.tscn", "name": "Qingyan", "chapter": "THE FOX WEDDING",
		"background": preload("res://assets/chapter3/backgrounds/moon_bamboo_wedding_pixel_v1.png"),
		"role": "A masked guide at a thread-thin boundary",
		"portrait": preload("res://assets/chapter3/pixel/qingyan_idle.png"),
		"intro": "On a rainy mountain road, a man in a white fox mask tells Xiaoyu to stop. A red thread has drifted to her shoes.",
		"summary": "Xiaoyu only wanted shelter. Qingyan tried to keep her beyond the wedding's boundary. The foxfire has fallen quiet, but the red thread still leads onward.",
		"story": "Xiaoyu followed a red lantern while looking for shelter. Qingyan stood in the road, wearing a white fox mask and a length of red thread around his wrist. He warned her that she had wandered somewhere unsafe.\n\nRain carried a thread to her shoes. Qingyan called it a threshold, though even he thought it was rather thin. He did not attack because she had spoken out of turn: he was trying to push her out before the ceremony drew her farther in.\n\nXiaoyu raised her umbrella against the thread and the foxfire. When the flames fell quiet, the mountain road and its strange wedding remained. This encounter records the beginning of Qingyan's story; the promises behind his mask are still waiting to be understood."
	},
	{
		"scene": "res://chapter4.tscn", "name": "Faceless Spirit", "chapter": "BORROWED SMILES",
		"background": preload("res://assets/chapter4/rain_market.png"),
		"portrait": preload("res://assets/chapter4/paper_stand.png"), "role": "A spirit with a borrowed smile",
		"intro": "A small spirit greets each stranger with a different face.",
		"summary": "A lollipop brought back the taste of a summer shared with friends.",
		"story": "The spirit practiced every smile until it forgot what it liked. After the fight Xiaoyu bumped into it. It was still choosing an angry face when she offered it a lollipop. The sweetness recalled a summer with friends who already loved it. This time the smile came by itself."
	},
	{
		"scene": "res://chapter5.tscn", "name": "Hiroki", "chapter": "THE LAST PLAYER",
		"background": preload("res://assets/chapter5/cherry-tree-meadow-ground.png"),
		"portrait": preload("res://assets/chapter5/hiroki-pixel-laptop.png"), "portrait_region": Rect2(358, 65, 733, 925),
		"unlock_hint": "Clear Chapter 4", "role": "A boy looking for a second player",
		"intro": "A boy beneath the cherry tree has been waiting for someone to try his game with him.",
		"summary": "They played one round together. Hiroki saved it twice.",
		"story": "Hiroki always meant to go out and play after he finished his work. Xiaoyu met what remained of him under the cherry tree. He invited her to play the game he had made. He caught her, laughed, and for a moment forgot he could not promise her another round. He saved the one they shared."
	}
]

# Chinese for the entries above, by scene and field.
const ZH := {
	"res://chapter0.tscn": {
		"name": "伞妖", "chapter": "拾来的伞", "role": "一把旧蓝伞",
		"intro": "大门紧闭的老宅外，有什么东西在木箱里敲个不停。",
		"summary": "十滴雨，带回了一个熟悉的老声音。",
		"story": "那户人家搬走时，蓝伞被留在了木箱里。它一直盼着再淋一次雨。小语替它接住了十滴雨。往后就算是晴天，她们也一起走。"
	},
	"res://chapter1.tscn": {
		"name": "外婆", "chapter": "未见之春", "chapter_title": "无尽之丝", "role": "一只等待翅膀的蚕",
		"intro": "雨里，一位老婆婆坐在纺车旁。她说自己烫得厉害，可她没有水壶，夜也很冷。",
		"summary": "她结茧，是为了变成新的模样。还没见到天空，丝就被抽走了。小语留下来听她说完；外婆终于听见了雨声。",
		"story": "外婆曾经是一只蚕。她结了茧，以为那是等翅膀长出来的小屋。可人们把茧放进滚水，抽走了丝。她始终没能看见外面的天。\n\n许久以后，那阵灼热的记忆仍然困着她。她坐在冷雨中的纺车旁，要雨再加把劲。她的恐惧化成白丝，在身边抽打。\n\n小语无法改变已经发生的事，也找不到能让它变得公平的话。可她还是听完了。等白丝安静下来，外婆终于分清了雨声和记忆里的水声。她请小语记住其他的蚕：它们也曾等着翅膀。"
	},
	"res://chapter2.tscn": {
		"name": "桃花妖", "chapter": "桃花雨", "role": "守着一句没说出口的邀请",
		"intro": "安静的井边，一位妖灵请小语别把水弄皱。花影底下，似乎还留着谁的倒影。",
		"summary": "她想等花开得更好看些再开口。她想邀请的那个人，却不会再来了。水面动了的时候，小语说，愿意陪她坐一会儿。",
		"story": "曾有一位客人到桃园里读诗。桃花妖躲在树后看着。每个傍晚，她都想请他明晚再来；每个傍晚，她又决定等花开得更好看一点。\n\n后来他不再来了。她把他的倒影留在静止的水里，仿佛一圈涟漪就会把他带走。她用花枝和风守着那片安静，说不出那句从未说出口的话。\n\n水终于动了。她承认，这一回留不住他了。小语没有许诺把他带回来，只说愿意在园子里陪她坐一会儿。桃花妖问了她的名字，然后祝她一路平安。"
	},
	"res://chapter3.tscn": {
		"name": "青砚", "chapter": "狐嫁", "role": "细线边界上的蒙面引路人",
		"intro": "下着雨的山路上，一个戴白狐面具的男人叫小语站住。一根红线漂到了她的鞋边。",
		"summary": "小语只想找个地方避雨。青砚想把她拦在婚礼的边界之外。狐火安静下来了，红线却仍然通向前方。",
		"story": "小语为了避雨，跟着一盏红灯笼往前走。青砚站在路中央，戴着白狐面具，手腕上缠着一段红线。他警告她，她闯进了不安全的地方。\n\n雨水把一根红线冲到她的鞋边。青砚说那是门槛，尽管连他自己也觉得太细了些。他出手，并不是因为她说错了话：他想在仪式把她拉得更深之前，先把她推出去。\n\n小语举起伞，挡住红线和狐火。火焰安静下来之后，山路和那场奇怪的婚礼还在。这次相遇只是青砚故事的开头；他面具后面的那些承诺，还等着被人明白。"
	},
	"res://chapter4.tscn": {
		"name": "纸灯妖", "chapter": "借来的笑脸", "role": "一张借来的笑脸",
		"intro": "一只小妖怪，对每个陌生人都换一张不同的脸。",
		"summary": "一根棒棒糖，带回了和朋友们一起过的那个夏天的味道。",
		"story": "这只妖怪把每一种笑都练熟了，却忘了自己喜欢什么。打完之后，小语不小心撞了它一下。它还在挑一张生气的脸，她已经递来一根棒棒糖。那股甜味让它想起一个夏天：那时的朋友们本来就喜欢它。这一回，笑是自己出来的。"
	},
	"res://chapter5.tscn": {
		"name": "弘树", "chapter": "最后一个玩家", "unlock_hint": "通关第四章解锁", "role": "等待第二位玩家的少年",
		"intro": "樱花树下的少年一直在等人来试试他的双人游戏。",
		"summary": "他们一起玩了一局。弘树把那一局存了两遍。",
		"story": "弘树总想着，等手上的事做完了，就能去找人玩。小语在樱花树下遇见了他留在代码里的身影。弘树请她玩自己做的游戏。他追上她，笑出了声，一时忘了他已经不能答应陪她再玩一局。于是他把这一局存了下来。"
	}
}

# The entry's text in the chosen language.
static func text(entry: Dictionary, field: String) -> String:
	if LANG.is_zh() and ZH.has(entry.scene) and ZH[entry.scene].has(field):
		return ZH[entry.scene][field]
	return entry.get(field, "")

static func portrait_texture(entry: Dictionary) -> Texture2D:
	var texture: Texture2D = entry.portrait
	if not entry.has("portrait_region"):
		return texture
	var cropped := AtlasTexture.new()
	cropped.atlas = texture
	cropped.region = entry.portrait_region
	return cropped

static func find(scene: String) -> Dictionary:
	for entry in ENTRIES:
		if entry.scene == scene:
			return entry
	return {}
