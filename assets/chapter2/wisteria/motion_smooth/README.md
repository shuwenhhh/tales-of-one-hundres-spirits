# 紫藤妖：起跳、空中施法、落地与转身

本次新增 24 张实际绘制的像素姿势：jump/ 内 16 张，turn/ 内 8 张。由内置 image_gen.imagegen 生成后切为独立透明 PNG，统一 192×192、脚底坐标 (96,182)。完整提示词见 GENERATION.json，各帧切分和缩放参数见子目录 frames.json。

跳跃增加 0.22 秒屈膝预备，升空和下降各约 0.40–0.48 秒，使用速度首尾平滑的曲线。依次经过屈膝、蹬地、升空、抬枝、放出花瓣、下降、屈膝落地和站稳。袖口、裙摆和头发的变化来自新的逐帧图形。

转身为 0.42 秒的八姿势过渡，真正经过侧身、正面、另一侧身。途中再次改变朝向会沿当前进度反转，不重新从第一帧播放。取消本角色原先把宽度压成细条后再翻面的方式；手中花枝也随转身连续改变方向。

实现：scripts/wisteria_motion_frames.gd。验证：scripts/verify_wisteria_motion.gd。运行预览：art_review/chapter2/motion_smooth/jump-and-turn.gif。
