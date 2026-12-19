"""Build EnglishApp/Resources/skills.json: reading passages and writing prompts for each CEFR level.

Texts, questions and prompts are written by MeoLingo. Difficulty follows the CEFR descriptors for reading
("can understand short simple texts" at A1 up to "can understand virtually all forms of written language"
at C2) and the vocabulary and grammar already taught at that level.

Run: python -I data/tools/build_skills.py
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "EnglishApp" / "Resources" / "skills.json"
sys.path.insert(0, str(Path(__file__).resolve().parent))
import explain_notes  # noqa: E402


def R(pid, level, title, title_vi, text, questions):
    """A reading passage. questions: (question, [options], index of the right option, explanation in Vietnamese)."""
    return {"id": pid, "level": level, "title": title, "titleVi": title_vi, "text": text.strip(),
            "questions": [{"question": q, "options": o, "answer": a, "explain": e} for q, o, a, e in questions]}


def W(wid, level, title, title_vi, prompts):
    """A writing set. prompts: (Vietnamese sentence, [accepted English answers], tip in Vietnamese)."""
    return {"id": wid, "level": level, "title": title, "titleVi": title_vi,
            "prompts": [{"vi": vi, "answers": ans, "tip": tip} for vi, ans, tip in prompts]}


READING = [
    # ---------------- A1 ----------------
    R("r-a1-1", "A1", "My Family", "Gia đình tôi", """
My name is Lan. I am twelve years old and I live in Hanoi. There are four people in my family: my father, my mother, my brother and me. My father is a doctor. He works in a big hospital. My mother is a teacher. My brother, Minh, is eight. He likes football and cats. We have a small cat called Mimi. On Sundays, we eat lunch at my grandmother's house.
""", [
        ("How old is Lan?", ["Eight", "Twelve", "Twenty"], 1, "Câu đầu: \"I am twelve years old\"."),
        ("What does her father do?", ["He is a teacher.", "He is a doctor.", "He is a driver."], 1, "\"My father is a doctor.\""),
        ("What does Minh like?", ["Football and cats", "Music and dogs", "Books and fish"], 0, "\"He likes football and cats.\""),
        ("Where do they eat lunch on Sundays?", ["At school", "At a restaurant", "At their grandmother's house"], 2, "\"On Sundays, we eat lunch at my grandmother's house.\""),
    ]),
    R("r-a1-2", "A1", "A Day at School", "Một ngày ở trường", """
Tom goes to school by bus. School starts at eight o'clock. His first lesson is English. He loves English because the teacher is funny. At ten o'clock, the students have a break. Tom eats an apple and plays with his friends. Lunch is at twelve. In the afternoon, he has maths and art. School finishes at four. Then Tom walks home with his sister.
""", [
        ("How does Tom go to school?", ["By bike", "By bus", "On foot"], 1, "\"Tom goes to school by bus.\""),
        ("Why does Tom love English?", ["It is easy.", "The teacher is funny.", "His sister teaches it."], 1, "\"He loves English because the teacher is funny.\""),
        ("What does Tom eat at the break?", ["A sandwich", "A banana", "An apple"], 2, "\"Tom eats an apple\"."),
        ("What time does school finish?", ["At twelve", "At four", "At eight"], 1, "\"School finishes at four.\""),
    ]),
    R("r-a1-3", "A1", "At the Market", "Ở chợ", """
Every Saturday morning, Mai and her mother go to the market. The market is near their house, so they walk there. Mai's mother buys rice, fish and vegetables. Mai likes the fruit stall. Today she wants mangoes and bananas. The mangoes are yellow and sweet. They are not expensive. Mai's mother also buys some flowers for the kitchen table. They go home at ten o'clock.
""", [
        ("When do they go to the market?", ["On Saturday morning", "On Sunday evening", "Every day"], 0, "\"Every Saturday morning\"."),
        ("Why do they walk to the market?", ["They have no car.", "It is near their house.", "They like walking."], 1, "\"The market is near their house, so they walk there.\""),
        ("What fruit does Mai want today?", ["Apples and oranges", "Mangoes and bananas", "Grapes"], 1, "\"Today she wants mangoes and bananas.\""),
        ("What are the flowers for?", ["For her teacher", "For the kitchen table", "For her grandmother"], 1, "\"some flowers for the kitchen table\"."),
    ]),
    # ---------------- A2 ----------------
    R("r-a2-1", "A2", "A Trip to Da Lat", "Chuyến đi Đà Lạt", """
Last summer, Hoa and her friends went to Da Lat for three days. They took a night bus from Ho Chi Minh City and arrived early in the morning. The weather was cool and fresh, very different from the hot city. On the first day, they visited a flower garden and took lots of photos. On the second day, they rented bikes and rode around Xuan Huong Lake. In the evening, they drank hot milk at the night market. Hoa wants to go back next year, but in winter, because she has heard it is even more beautiful.
""", [
        ("How did they travel to Da Lat?", ["By plane", "By night bus", "By train"], 1, "\"They took a night bus\"."),
        ("What was the weather like?", ["Hot and dry", "Cool and fresh", "Rainy and windy"], 1, "\"The weather was cool and fresh\"."),
        ("What did they do on the second day?", ["They visited a garden.", "They rode bikes around a lake.", "They went shopping."], 1, "\"they rented bikes and rode around Xuan Huong Lake\"."),
        ("Why does Hoa want to go back in winter?", ["It is cheaper.", "She has heard it is more beautiful.", "Her friends are free then."], 1, "\"because she has heard it is even more beautiful\"."),
    ]),
    R("r-a2-2", "A2", "My New Neighbour", "Người hàng xóm mới", """
A new family moved into the flat next to ours last month. At first, I thought they were not very friendly because they never said hello. Then one evening, there was a power cut in our building. Mrs Park, the mother, knocked on our door with some candles. She explained that her family had just arrived from Korea and did not speak much English yet. Since then, she has taught my mother how to make kimchi, and my mother has shown her the best local markets. Now our families have dinner together every Friday.
""", [
        ("When did the new family arrive?", ["Last week", "Last month", "Last year"], 1, "\"moved into the flat next to ours last month\"."),
        ("Why did the writer think they were unfriendly?", ["They were noisy.", "They never said hello.", "They had a big dog."], 1, "\"because they never said hello\"."),
        ("Why didn't they say hello at first?", ["They were busy.", "They didn't speak much English yet.", "They were shy children."], 1, "\"did not speak much English yet\"."),
        ("What happens every Friday now?", ["They go to the market.", "They have dinner together.", "They learn Korean."], 1, "\"Now our families have dinner together every Friday.\""),
    ]),
    R("r-a2-3", "A2", "The Lost Phone", "Chiếc điện thoại bị mất", """
On Monday, Nam left his phone on the bus. He only noticed when he got to the office and wanted to call his boss. He felt terrible because all his photos were on it. He used his colleague's phone to call his own number. A woman answered. She said she had found the phone under a seat and was going to take it to the bus station. Nam thanked her many times. After work, he went to the station and got his phone back. Now he always checks his pockets before he gets off the bus.
""", [
        ("Where did Nam leave his phone?", ["At home", "In the office", "On the bus"], 2, "\"Nam left his phone on the bus\"."),
        ("When did he notice?", ["When he got to the office", "When he got home", "On Tuesday"], 0, "\"He only noticed when he got to the office\"."),
        ("How did he find the phone?", ["He called his own number.", "The police found it.", "His boss had it."], 0, "\"He used his colleague's phone to call his own number.\""),
        ("What does Nam do now?", ["He doesn't take the bus.", "He checks his pockets before getting off.", "He keeps his phone at home."], 1, "\"he always checks his pockets before he gets off the bus\"."),
    ]),
    # ---------------- B1 ----------------
    R("r-b1-1", "B1", "Learning to Cook", "Học nấu ăn", """
When I started university, I couldn't cook anything except instant noodles. For the first few months, I spent most of my money on takeaways, and I didn't feel very healthy. So I decided to teach myself. I began with simple dishes, like fried rice and vegetable soup, following videos online. Some of my early meals were a disaster – I once burnt a pan so badly that I had to throw it away. But slowly I got better. Cooking at home has saved me a lot of money, and I've discovered that I actually enjoy it. Last weekend, I cooked dinner for six friends, and everyone asked for the recipe.
""", [
        ("What could the writer cook at first?", ["Fried rice", "Only instant noodles", "Vegetable soup"], 1, "\"I couldn't cook anything except instant noodles\"."),
        ("Why did the writer decide to learn?", ["Takeaways were expensive and unhealthy.", "A friend asked him to.", "He wanted to be a chef."], 0, "Tiền tiêu vào đồ mang về, lại \"didn't feel very healthy\"."),
        ("What happened to one pan?", ["He lost it.", "He burnt it and threw it away.", "He gave it to a friend."], 1, "\"I once burnt a pan so badly that I had to throw it away\"."),
        ("How did the friends react to the dinner?", ["They didn't like it.", "They asked for the recipe.", "They left early."], 1, "\"everyone asked for the recipe\"."),
    ]),
    R("r-b1-2", "B1", "Working from Home", "Làm việc tại nhà", """
Since last year, Linh has worked from home three days a week. She says the biggest advantage is that she doesn't waste two hours a day travelling to the office. She uses that time to exercise and to have breakfast with her children. However, working from home is not always easy. Sometimes it is hard to concentrate because her neighbours are noisy, and she misses chatting with her colleagues. To solve these problems, she has made a small office in her spare room and she meets her team in a café once a month. Overall, she feels happier and more relaxed than before.
""", [
        ("How often does Linh work from home?", ["Every day", "Three days a week", "Once a month"], 1, "\"three days a week\"."),
        ("What is the biggest advantage for her?", ["She earns more money.", "She doesn't travel two hours a day.", "She can sleep longer."], 1, "\"she doesn't waste two hours a day travelling\"."),
        ("What is one problem she has?", ["Her computer is slow.", "Her neighbours are noisy.", "Her boss calls too often."], 1, "\"her neighbours are noisy\"."),
        ("How does she feel overall?", ["Lonely", "Happier and more relaxed", "More tired"], 1, "\"she feels happier and more relaxed than before\"."),
    ]),
    R("r-b1-3", "B1", "An Unusual Hobby", "Một sở thích khác thường", """
Most people collect stamps or coins, but my uncle collects old maps. He bought his first one at a market in Hoi An when he was a student, and now he has more than two hundred. Some of them show cities that have changed completely; others contain mistakes, such as islands that do not exist. My uncle says the mistakes are the most interesting part, because they show what people believed at the time. He keeps the maps in special boxes away from sunlight, which can damage the paper. Next year, a local museum is going to display some of his collection.
""", [
        ("What does the uncle collect?", ["Stamps", "Coins", "Old maps"], 2, "\"my uncle collects old maps\"."),
        ("Where did he buy the first one?", ["In a museum", "At a market in Hoi An", "Online"], 1, "\"at a market in Hoi An\"."),
        ("Why does he like the mistakes most?", ["They are funny.", "They show what people believed then.", "They are worth more money."], 1, "\"they show what people believed at the time\"."),
        ("Why are the maps kept away from sunlight?", ["Sunlight can damage the paper.", "The colours look better in the dark.", "The boxes are too small."], 0, "\"sunlight, which can damage the paper\"."),
    ]),
    # ---------------- B2 ----------------
    R("r-b2-1", "B2", "The Power of Habits", "Sức mạnh của thói quen", """
Many of us start the new year with ambitious plans: to exercise every day, read more or give up sugar. By February, most of these resolutions have been abandoned. According to researchers, the problem is not a lack of willpower but the way we try to change. Instead of making huge changes overnight, they recommend attaching a tiny new habit to something we already do. For example, if you want to read more, you could read one page every time you finish your morning coffee. Because the step is so small, it hardly requires any motivation, and over weeks it becomes automatic. Once the habit is established, it can gradually be expanded.
""", [
        ("What usually happens to new year's resolutions?", ["They are achieved by February.", "Most are abandoned by February.", "They become habits."], 1, "\"By February, most of these resolutions have been abandoned.\""),
        ("According to researchers, what is the real problem?", ["A lack of willpower", "The way people try to change", "Not having enough time"], 1, "\"the problem is not a lack of willpower but the way we try to change\"."),
        ("What do researchers recommend?", ["Changing everything at once", "Attaching a tiny habit to an existing one", "Exercising every morning"], 1, "\"attaching a tiny new habit to something we already do\"."),
        ("Why does a very small step work?", ["It hardly needs any motivation.", "It is more fun.", "Other people notice it."], 0, "\"it hardly requires any motivation\"."),
    ]),
    R("r-b2-2", "B2", "City or Countryside?", "Thành phố hay nông thôn?", """
For decades, young Vietnamese people have moved from villages to big cities in search of better jobs and education. Recently, however, a small but growing number are doing the opposite. Encouraged by fast internet and the chance to work remotely, some graduates are returning to their home provinces to start businesses, from organic farms to online shops selling local products. They point to cleaner air, lower living costs and closer family ties. Nevertheless, the move is not without difficulties: public services are often limited, and some find it hard to convince older relatives that a "real" job does not have to be in an office in the city.
""", [
        ("What is the traditional pattern described?", ["People moving from cities to villages", "Young people moving to big cities", "Families moving abroad"], 1, "\"young Vietnamese people have moved from villages to big cities\"."),
        ("What has encouraged some people to return?", ["Fast internet and remote work", "Higher salaries in villages", "Government money"], 0, "\"Encouraged by fast internet and the chance to work remotely\"."),
        ("Which is NOT mentioned as an advantage?", ["Cleaner air", "Lower living costs", "Better hospitals"], 2, "Bài nói dịch vụ công còn hạn chế, không nói bệnh viện tốt hơn."),
        ("What problem do some returners face with older relatives?", ["They want them to marry.", "They don't think it is a real job.", "They want money."], 1, "Khó thuyết phục người lớn rằng công việc \"thật\" không nhất thiết ở văn phòng thành phố."),
    ]),
    R("r-b2-3", "B2", "Plastic in the Ocean", "Rác nhựa dưới đại dương", """
Every year, millions of tonnes of plastic end up in the world's oceans. Large items, such as bottles and fishing nets, can trap and kill sea animals, but scientists are increasingly worried about microplastics – tiny pieces less than five millimetres long. These are produced when larger plastic breaks down, and they are now found everywhere, from Arctic ice to the fish on our plates. Cleaning them up is almost impossible, so experts argue that the only realistic solution is to stop plastic reaching the sea in the first place. This means better waste collection, especially in fast-growing coastal cities, as well as reducing single-use plastic.
""", [
        ("What are microplastics?", ["Plastic bottles", "Pieces under five millimetres", "Fishing nets"], 1, "\"tiny pieces less than five millimetres long\"."),
        ("How are microplastics produced?", ["Factories make them.", "Larger plastic breaks down.", "Fish produce them."], 1, "\"produced when larger plastic breaks down\"."),
        ("Why do experts focus on prevention?", ["Cleaning up microplastics is almost impossible.", "It is cheaper to clean the sea.", "Microplastics are harmless."], 0, "\"Cleaning them up is almost impossible\"."),
        ("Which solution is mentioned?", ["Better waste collection", "Banning fishing", "Building new beaches"], 0, "\"better waste collection, especially in fast-growing coastal cities\"."),
    ]),
    # ---------------- C1 ----------------
    R("r-c1-1", "C1", "The Science of Sleep", "Khoa học về giấc ngủ", """
For much of history, sleep was regarded as a passive state in which the brain simply switched off. Research over the past few decades has overturned this view. During deep sleep, the brain appears to consolidate memories, transferring information from short-term to long-term storage, while a recently discovered "cleaning" system flushes out waste products that build up during the day. Chronic sleep deprivation, by contrast, has been linked to impaired judgement, weakened immunity and a higher risk of heart disease. Despite this, many societies continue to treat sleeping less as a sign of dedication. Some researchers argue that a cultural shift is needed, comparable to the change in attitudes towards smoking.
""", [
        ("How was sleep traditionally viewed?", ["As an active process", "As a passive state", "As a waste of time"], 1, "\"regarded as a passive state in which the brain simply switched off\"."),
        ("What does the brain do during deep sleep, according to the text?", ["It stops working.", "It consolidates memories.", "It creates new cells."], 1, "\"the brain appears to consolidate memories\"."),
        ("Which effect of chronic sleep deprivation is mentioned?", ["Better concentration", "Weakened immunity", "Weight loss"], 1, "\"weakened immunity\" được nêu trong danh sách tác hại."),
        ("Why do researchers mention smoking?", ["Smoking causes poor sleep.", "Attitudes to sleep may need to change in a similar way.", "Smokers sleep less."], 1, "Cần thay đổi văn hóa \"comparable to the change in attitudes towards smoking\"."),
    ]),
    R("r-c1-2", "C1", "Why We Procrastinate", "Vì sao ta trì hoãn", """
Procrastination is often dismissed as laziness or poor time management, yet psychologists increasingly see it as an emotional problem. When a task makes us feel anxious, bored or insecure, delaying it offers immediate relief, even though we know the consequences will be worse later. In this sense, procrastination is less about avoiding work than about avoiding unpleasant feelings. This explains why simply telling people to "be more organised" rarely helps. More effective strategies tend to target the emotion directly: breaking a daunting task into manageable steps, for instance, or practising self-compassion rather than harsh self-criticism, which can paradoxically make people delay even more.
""", [
        ("How do psychologists increasingly view procrastination?", ["As laziness", "As an emotional problem", "As a medical illness"], 1, "\"psychologists increasingly see it as an emotional problem\"."),
        ("What does delaying a task offer?", ["Immediate relief", "Better results", "More free time later"], 0, "\"delaying it offers immediate relief\"."),
        ("Why does \"be more organised\" rarely help?", ["People don't listen.", "It doesn't address the emotion.", "It takes too long."], 1, "Vì trì hoãn là né cảm xúc khó chịu, không phải chuyện sắp xếp."),
        ("What can harsh self-criticism do?", ["Make people work faster", "Make people delay even more", "Improve self-esteem"], 1, "\"which can paradoxically make people delay even more\"."),
    ]),
    R("r-c1-3", "C1", "The Rise of Remote Learning", "Học trực tuyến lên ngôi", """
When schools closed during the pandemic, online learning was adopted almost overnight. For some students, the flexibility was liberating: they could learn at their own pace and revisit recorded lessons. For others, particularly those without a quiet room or a reliable connection, it deepened existing inequalities. Teachers, too, had mixed experiences, discovering useful digital tools while struggling to keep students engaged through a screen. Now that classrooms have reopened, most educators are not calling for a return to purely online teaching, nor for abandoning technology altogether. Instead, the emerging consensus favours a blended approach that combines the best of both.
""", [
        ("What advantage did some students find?", ["Free devices", "Learning at their own pace", "Shorter lessons"], 1, "\"they could learn at their own pace\"."),
        ("Who suffered most from online learning?", ["Students without a quiet room or reliable connection", "Teachers with good computers", "University students"], 0, "Học sinh không có phòng yên tĩnh hay mạng ổn định chịu thiệt nhất."),
        ("What did teachers struggle with?", ["Finding digital tools", "Keeping students engaged through a screen", "Getting paid"], 1, "\"struggling to keep students engaged through a screen\"."),
        ("What approach do most educators now favour?", ["Purely online teaching", "No technology at all", "A blended approach"], 2, "\"the emerging consensus favours a blended approach\"."),
    ]),
    # ---------------- C2 ----------------
    R("r-c2-1", "C2", "The Paradox of Choice", "Nghịch lý của sự lựa chọn", """
It seems self-evident that more choice is better: the freedom to select exactly what we want ought to make us happier. Yet a substantial body of research suggests otherwise. When confronted with an overwhelming array of options, people often find it harder to decide at all, and those who do decide are frequently less satisfied with their choice, haunted by the suspicion that one of the alternatives might have been superior. This phenomenon is particularly pronounced among "maximisers", who feel compelled to find the best possible option, as opposed to "satisficers", who settle for one that is good enough. The implication is not that choice is undesirable, but that beyond a certain point its benefits are outweighed by its psychological costs.
""", [
        ("What common assumption does the text question?", ["That choice is unimportant", "That more choice makes us happier", "That shopping is stressful"], 1, "Giả định \"more choice is better\" bị đặt câu hỏi."),
        ("How do people often feel after choosing from many options?", ["More confident", "Less satisfied", "Relieved"], 1, "\"frequently less satisfied with their choice\"."),
        ("Who are \"satisficers\"?", ["People who want the best option", "People who accept a good enough option", "People who never decide"], 1, "\"who settle for one that is good enough\"."),
        ("What is the writer's conclusion?", ["Choice should be eliminated.", "Beyond a point, choice has more costs than benefits.", "Maximisers are happier."], 1, "\"beyond a certain point its benefits are outweighed by its psychological costs\"."),
    ]),
    R("r-c2-2", "C2", "Language and Identity", "Ngôn ngữ và bản sắc", """
The language we speak is far more than a neutral instrument for exchanging information; it is bound up with how we perceive ourselves and how others perceive us. Bilingual speakers frequently report feeling like subtly different people in each of their languages – more assertive in one, perhaps, more reserved in another. Accents, too, carry social weight, and speakers may consciously or unconsciously adjust theirs to fit in, to signal belonging or, conversely, to assert their difference. When a community loses its language, therefore, it loses not merely a set of words but an irreplaceable way of understanding the world. This is why efforts to revitalise endangered languages are often as much about cultural survival as about linguistics.
""", [
        ("According to the text, language is…", ["only a tool for information", "connected with identity", "the same for everyone"], 1, "Ngôn ngữ \"bound up with how we perceive ourselves\"."),
        ("What do bilingual speakers often report?", ["Forgetting one language", "Feeling like slightly different people", "Speaking faster"], 1, "\"feeling like subtly different people in each of their languages\"."),
        ("Why might speakers change their accent?", ["To fit in or to show difference", "Because teachers require it", "To speak more quickly"], 0, "\"to fit in, to signal belonging or… to assert their difference\"."),
        ("What is lost when a language dies, according to the writer?", ["Only vocabulary", "A unique way of understanding the world", "Nothing important"], 1, "\"an irreplaceable way of understanding the world\"."),
    ]),
    R("r-c2-3", "C2", "Machines That Write", "Cỗ máy biết viết", """
Software capable of producing fluent text has provoked both enthusiasm and unease. Its advocates point to its potential to democratise writing, assisting those who struggle to express themselves and freeing professionals from routine drafting. Sceptics counter that fluency is not the same as understanding: such systems can generate plausible but entirely fabricated claims, and their apparent authority may lull readers into uncritical acceptance. There are also unresolved questions about authorship and accountability – if a machine helps write a report that contains errors, who bears responsibility? What seems clear is that the technology will not simply replace human judgement; if anything, it makes the ability to evaluate sources and detect falsehoods more indispensable than ever.
""", [
        ("What do advocates say the software can do?", ["Replace all writers", "Help people who struggle to express themselves", "Check facts perfectly"], 1, "\"assisting those who struggle to express themselves\"."),
        ("What is the sceptics' main concern?", ["The software is too slow.", "Fluency is not the same as understanding.", "It is too expensive."], 1, "\"fluency is not the same as understanding\"."),
        ("Which question is described as unresolved?", ["Who bears responsibility for errors", "How fast it can write", "Which language it uses"], 0, "\"who bears responsibility?\""),
        ("What does the writer conclude?", ["Human judgement will become unnecessary.", "Evaluating sources becomes even more important.", "The technology should be banned."], 1, "\"makes the ability to evaluate sources… more indispensable than ever\"."),
    ]),
]

WRITING = [
    W("w-a1", "A1", "Everyday sentences", "Câu thường ngày", [
        ("Tôi là học sinh.", ["I am a student.", "I'm a student."], "Dùng \"am\" với \"I\"; trước nghề nghiệp có \"a/an\"."),
        ("Cô ấy có hai con mèo.", ["She has two cats.", "She's got two cats.", "She has got two cats."], "Chủ ngữ \"she\" dùng \"has\"."),
        ("Chúng tôi sống ở Hà Nội.", ["We live in Hanoi.", "We live in Ha Noi."], "Thành phố dùng giới từ \"in\"."),
        ("Bố tôi uống cà phê mỗi sáng.", ["My father drinks coffee every morning.", "My dad drinks coffee every morning."], "Hiện tại đơn với \"he/she\": động từ thêm -s."),
        ("Hôm nay trời nóng.", ["It is hot today.", "It's hot today.", "Today it is hot.", "Today it's hot."], "Nói về thời tiết dùng \"It is…\"."),
        ("Bạn có thích bóng đá không?", ["Do you like football?"], "Câu hỏi hiện tại đơn: Do + you + động từ."),
    ]),
    W("w-a2", "A2", "Past and plans", "Quá khứ và dự định", [
        ("Hôm qua tôi đã đi thăm bà.", ["I visited my grandmother yesterday.", "Yesterday I visited my grandmother.", "I visited my grandma yesterday.", "Yesterday I visited my grandma."], "Quá khứ đơn: visit → visited."),
        ("Chúng tôi sẽ đi biển vào cuối tuần này.", ["We are going to the beach this weekend.", "We're going to the beach this weekend.", "We will go to the beach this weekend.", "We'll go to the beach this weekend.", "We are going to go to the beach this weekend."], "Kế hoạch tương lai: be going to hoặc hiện tại tiếp diễn."),
        ("Anh ấy cao hơn anh trai mình.", ["He is taller than his brother.", "He's taller than his brother."], "So sánh hơn: tall → taller than."),
        ("Tôi chưa từng đến Nhật Bản.", ["I have never been to Japan.", "I've never been to Japan."], "Hiện tại hoàn thành với \"never\"; \"been to\" = đã từng đến."),
        ("Bạn nên ngủ sớm hơn.", ["You should go to bed earlier.", "You should sleep earlier."], "Lời khuyên dùng \"should\" + động từ nguyên mẫu."),
        ("Lúc 8 giờ tối qua tôi đang xem phim.", ["I was watching a film at 8 o'clock last night.", "At 8 o'clock last night I was watching a film.", "I was watching a movie at 8 o'clock last night.", "I was watching a film at 8 pm last night.", "At 8 pm last night I was watching a film."], "Quá khứ tiếp diễn: was/were + V-ing."),
    ]),
    W("w-b1", "B1", "Opinions and experiences", "Ý kiến và trải nghiệm", [
        ("Tôi đã học tiếng Anh được ba năm.", ["I have been learning English for three years.", "I've been learning English for three years.", "I have learnt English for three years.", "I have learned English for three years.", "I've learnt English for three years.", "I've learned English for three years."], "Hành động kéo dài đến nay: hiện tại hoàn thành (tiếp diễn) + for."),
        ("Nếu trời mưa, chúng tôi sẽ ở nhà.", ["If it rains, we will stay at home.", "If it rains, we'll stay at home.", "We will stay at home if it rains.", "If it rains, we will stay home.", "We'll stay at home if it rains."], "Câu điều kiện loại 1: If + hiện tại đơn, will + V."),
        ("Cuốn sách mà bạn đưa tôi rất hay.", ["The book that you gave me is very interesting.", "The book you gave me is very interesting.", "The book which you gave me is very interesting.", "The book that you gave me was very interesting.", "The book you gave me was very good."], "Mệnh đề quan hệ với that/which (có thể bỏ)."),
        ("Ngôi nhà này được xây năm 1990.", ["This house was built in 1990."], "Bị động quá khứ: was + V3 (build → built)."),
        ("Cô ấy nói rằng cô ấy mệt.", ["She said that she was tired.", "She said she was tired."], "Câu gián tiếp: lùi thì am/is → was."),
        ("Tôi đang mong được gặp bạn.", ["I am looking forward to seeing you.", "I'm looking forward to seeing you.", "I look forward to seeing you."], "\"look forward to\" + V-ing."),
    ]),
    W("w-b2", "B2", "Complex ideas", "Diễn đạt ý phức tạp", [
        ("Giá như tôi đã học chăm hơn.", ["I wish I had studied harder.", "If only I had studied harder."], "Ước điều trái với quá khứ: wish + quá khứ hoàn thành."),
        ("Nếu tôi là bạn, tôi sẽ nhận công việc đó.", ["If I were you, I would take that job.", "If I were you, I'd take that job.", "If I were you, I would accept that job.", "I would take that job if I were you."], "Điều kiện loại 2: If I were you, I would…"),
        ("Dù trời mưa, họ vẫn chơi bóng.", ["Although it was raining, they played football.", "Although it rained, they played football.", "Even though it was raining, they played football.", "Despite the rain, they played football.", "In spite of the rain, they played football.", "They played football although it was raining."], "Although + mệnh đề; Despite + danh từ."),
        ("Lẽ ra bạn nên nói với tôi sớm hơn.", ["You should have told me earlier.", "You should've told me earlier."], "Trách việc đã không làm: should have + V3."),
        ("Đến năm 2030, chúng tôi sẽ hoàn thành dự án.", ["By 2030, we will have finished the project.", "By 2030 we will have finished the project.", "We will have finished the project by 2030.", "By 2030, we will have completed the project.", "We will have completed the project by 2030."], "Tương lai hoàn thành: will have + V3, đi với \"by\"."),
        ("Việc học ngoại ngữ đòi hỏi sự kiên nhẫn.", ["Learning a foreign language requires patience.", "Learning a foreign language needs patience.", "Learning foreign languages requires patience."], "Danh động từ (V-ing) làm chủ ngữ."),
    ]),
    W("w-c1", "C1", "Formal writing", "Văn phong trang trọng", [
        ("Hiếm khi tôi thấy một cảnh đẹp như vậy.", ["Rarely have I seen such a beautiful view.", "Rarely have I seen such a beautiful sight.", "Seldom have I seen such a beautiful view."], "Đảo ngữ sau trạng từ phủ định: Rarely have I…"),
        ("Chính sự kiên trì đã giúp cô ấy thành công.", ["It was persistence that helped her succeed.", "It was her persistence that helped her succeed.", "It was perseverance that helped her succeed.", "It was her perseverance that helped her succeed."], "Câu chẻ nhấn mạnh: It was … that …"),
        ("Đáng lẽ chúng ta đã có thể tránh được tai nạn đó.", ["We could have avoided that accident.", "We could have avoided the accident.", "That accident could have been avoided.", "The accident could have been avoided."], "Khả năng trong quá khứ không xảy ra: could have + V3."),
        ("Người ta cho rằng ông ấy là nhà văn giỏi nhất của thời đại.", ["He is said to be the best writer of his time.", "It is said that he is the best writer of his time.", "He is considered to be the best writer of his time.", "He is considered the best writer of his time.", "He is believed to be the best writer of his time."], "Bị động tường thuật: He is said to be… / It is said that…"),
        ("Nếu không có sự giúp đỡ của bạn, tôi đã thất bại.", ["Without your help, I would have failed.", "If it hadn't been for your help, I would have failed.", "If it had not been for your help, I would have failed.", "Had it not been for your help, I would have failed.", "But for your help, I would have failed."], "Điều kiện loại 3 / \"Without…\" + would have V3."),
        ("Tôi không quen với việc dậy sớm.", ["I am not used to getting up early.", "I'm not used to getting up early.", "I am not used to waking up early.", "I'm not used to waking up early."], "\"be used to\" + V-ing = quen với."),
    ]),
    W("w-c2", "C2", "Nuanced expression", "Diễn đạt tinh tế", [
        ("Lẽ ra anh ấy không nên nói điều đó, dù nó có đúng đi nữa.", ["He shouldn't have said that, even if it was true.", "He should not have said that, even if it was true.", "He shouldn't have said that, true though it may have been.", "He should not have said that, however true it was."], "should not have + V3; \"even if\" nhượng bộ."),
        ("Không đời nào tôi lại đồng ý với kế hoạch đó.", ["Under no circumstances would I agree to that plan.", "There is no way I would agree to that plan.", "No way would I agree to that plan.", "On no account would I agree to that plan."], "Đảo ngữ nhấn mạnh: Under no circumstances would I…"),
        ("Đã đến lúc chúng ta phải hành động.", ["It is high time we acted.", "It's high time we acted.", "It is time we acted.", "It's time we took action.", "It is high time we took action."], "\"It's (high) time\" + quá khứ đơn."),
        ("Càng đọc nhiều, bạn càng hiểu sâu.", ["The more you read, the deeper you understand.", "The more you read, the more deeply you understand.", "The more you read, the more you understand."], "So sánh kép: The more…, the more…"),
        ("Dù có chuyện gì xảy ra, tôi vẫn ủng hộ bạn.", ["Whatever happens, I will support you.", "Whatever happens, I'll support you.", "No matter what happens, I will support you.", "No matter what happens, I'll support you.", "Whatever happens, I will stand by you."], "Whatever / No matter what + mệnh đề."),
        ("Lẽ ra tôi đã đến đúng giờ nếu không bị kẹt xe.", ["I would have arrived on time if I hadn't been stuck in traffic.", "I would have arrived on time if I had not been stuck in traffic.", "Had I not been stuck in traffic, I would have arrived on time.", "If I hadn't been stuck in traffic, I would have arrived on time.", "I'd have arrived on time if I hadn't been stuck in traffic."], "Điều kiện loại 3, có thể đảo ngữ: Had I not…"),
    ]),
]


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    errors = []
    ids = set()
    for p in READING:
        if p["id"] in ids:
            errors.append(f"duplicate id {p['id']}")
        ids.add(p["id"])
        for q in p["questions"]:
            if not 0 <= q["answer"] < len(q["options"]):
                errors.append(f"{p['id']}: answer out of range in '{q['question']}'")
            if len(set(q["options"])) != len(q["options"]):
                errors.append(f"{p['id']}: repeated option in '{q['question']}'")
    for w in WRITING:
        for pr in w["prompts"]:
            if not pr["answers"]:
                errors.append(f"{w['id']}: prompt without answers")
            for a in pr["answers"]:
                if not re.search(r"[.?!]$", a):
                    errors.append(f"{w['id']}: answer without final punctuation: {a}")
    if not errors:
        # Why each wrong option is wrong (data/explain/reading.txt).
        notes, errors = explain_notes.load("reading.txt")
        errors += explain_notes.attach(notes, [(f"{p['id']}-{i}", q, q["answer"])
                                               for p in READING for i, q in enumerate(p["questions"], 1)])
    if errors:
        print("\n".join(errors))
        sys.exit(1)
    OUT.write_text(json.dumps({"version": 1, "reading": READING, "writing": WRITING}, ensure_ascii=False, indent=1),
                   encoding="utf-8")
    words = {lvl: sum(len(p["text"].split()) for p in READING if p["level"] == lvl) // 3 for lvl in ["A1", "A2", "B1", "B2", "C1", "C2"]}
    print(f"OK: {len(READING)} passages, {sum(len(w['prompts']) for w in WRITING)} writing prompts; average words per passage {words}")


if __name__ == "__main__":
    main()
