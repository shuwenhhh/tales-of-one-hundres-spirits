extends RefCounted

# Keep the approved Chinese copy together; lang_en.gd supplies the other language.
const OPENING: Array[String] = [
	"小语：……香风留美人。",
	"紫藤妖：你为什么偷看我的诗？",
	"小语：对不起，我只是看见书页被风吹开了……",
	"紫藤妖：放下。谁也不许碰它。",
	"小语：你别生气，我这就——",
	"紫藤妖：别再念了！",
]

const AFTER: Array[String] = [
	"小语：我没有弄坏它。方才，是我冒失了。",
	"紫藤妖：……他留下的东西，已经不多了。",
	"小语：是写诗的人吗？",
	"紫藤妖：嗯。他从前常在树下读诗。我趁他睡着，悄悄替他续上几句。",
	"小语：他知道是你吗？",
	"紫藤妖：有一晚，他假装睡着，在井水里看见了我。从那以后，他每晚都会来。",
	"小语：后来呢？",
	"紫藤妖：他说，等这一架花谢了，就要回乡。我舍不得，便一日接一日地开花。",
	"紫藤妖：可花还没谢，他便被人带走了。此后，再没有回来。",
	"小语：所以，你一直守着这本诗集。",
	"紫藤妖：那些字，我怕忘了……连他停在哪一处，什么时候抬头，我都还记得。",
	"小语：这一次，我可以听你念吗？",
	"紫藤妖：……好。你坐近一些。",
]

const AGAIN: Array[String] = [
	"紫藤妖：要坐一会儿吗？石凳上的落花，我已经拂干净了。",
	"小语：好。这回，换你念给我听。",
]

# Key by the source line, so translations and unrelated conversations cannot
# accidentally show a recollection. No backstory pictures before the fight.
static func memory_for(raw: String) -> String:
	if raw in [AFTER[3], AFTER[4]]:
		return "writing"
	if raw in [AFTER[5], AFTER[6], AFTER[7], AFTER[8]]:
		return "well"
	return ""
