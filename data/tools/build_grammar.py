"""Build EnglishApp/Resources/grammar.json: the grammar lessons, the 12-tense table and the plan for later levels.

Explanations, examples and exercises are MeoLingo's own writing (Vietnamese explanations for Vietnamese learners),
following the CEFR A1 grammar points. Spelling is British, like the Oxford word list the app uses.

    python data/tools/build_grammar.py

Each lesson has 10 exercises: 4 choice, 3 fill, 3 order. The script checks that every exercise has exactly one
correct answer in the form the app expects, and stops on the first problem.
"""
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = ROOT / "EnglishApp" / "Resources" / "grammar.json"
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import explain_notes  # noqa: E402
from grammar_lib import BLANK, C, E, F, L, M, O, S  # noqa: E402

A1 = [
    L(1, "Động từ to be", "am · is · are",
      "“To be” nghĩa là “là”, “thì”, “ở”. Dùng để nói tên, tuổi, nghề nghiệp, quê quán, cảm xúc và nơi chốn.",
      [
          S("Chọn am, is hay are", "Động từ to be đổi theo chủ ngữ.",
            ["I → am", "He / She / It → is", "You / We / They → are"],
            [E("I am a student.", "Tôi là học sinh.", "am"),
             E("She is happy.", "Cô ấy vui.", "is"),
             E("They are at school.", "Họ đang ở trường.", "are")]),
          S("Viết tắt khi nói", "Khi nói và viết thân mật, người ta thường viết tắt.",
            ["I am → I'm", "he is → he's · it is → it's", "you are → you're · they are → they're"],
            [E("It's cold today.", "Hôm nay trời lạnh.", "It's"),
             E("We're good friends.", "Chúng tôi là bạn thân.", "We're")]),
          S("Phủ định và câu hỏi",
            "Phủ định: thêm not sau be. Câu hỏi: đưa be lên trước chủ ngữ. Trả lời ngắn dùng lại be.",
            ["He is not (isn't) a doctor.", "They are not (aren't) here.", "Are you tired? – Yes, I am. / No, I'm not."],
            [E("My room isn't big.", "Phòng tôi không rộng.", "isn't"),
             E("Is your dad at home?", "Bố bạn có ở nhà không?", "Is")]),
      ],
      [M("I happy.", "I am happy.",
         "Tiếng Việt nói “Tôi vui” không cần “là”, nhưng tiếng Anh luôn phải có be trước tính từ."),
       M("Yes, I'm.", "Yes, I am.", "Câu trả lời ngắn khẳng định không viết tắt.")],
      [
          C("My parents ___ teachers.", "Bố mẹ tôi là giáo viên.", ["am", "is", "are", "be"], "are",
            "“My parents” là số nhiều (giống they) nên dùng are."),
          C("I ___ ten years old.", "Tôi mười tuổi.", ["am", "is", "are", "be"], "am",
            "Chủ ngữ I luôn đi với am."),
          C("___ your sister a nurse?", "Chị bạn là y tá phải không?", ["Am", "Is", "Are", "Do"], "Is",
            "“Your sister” là she. Câu hỏi đưa is lên đầu câu."),
          C("Are you hungry? – No, I ___.", "Bạn đói không? – Không, tôi không đói.",
            ["am not", "isn't", "aren't", "not"], "am not",
            "Trả lời ngắn phủ định với I: No, I'm not (I am not)."),
          F("I ___ hungry.", "not / be", "Tôi không đói.", ["am not", "'m not"],
            "I + am not. Viết tắt: I'm not."),
          F("The cat ___ under the table.", "be", "Con mèo ở dưới gầm bàn.", ["is", "'s"],
            "“The cat” là it nên dùng is."),
          F("___ they your friends?", "be", "Họ là bạn của bạn à?", ["Are"],
            "Câu hỏi với they: Are they…?"),
          O("Anh trai tôi không cao.", "My brother isn't tall.", ["is"],
            "Phủ định với he/she/it: isn't."),
          O("Bạn có mệt không?", "Are you tired?", ["Is"],
            "Câu hỏi với you: Are you…?"),
          O("Chúng tôi đang ở trong lớp học.", "We are in the classroom.", ["is"],
            "We đi với are."),
      ]),

    L(2, "Đại từ và sở hữu", "I · me · my · Lan's",
      "Đại từ dùng thay cho tên người, vật. Tiếng Anh có ba dạng: làm chủ ngữ (I), làm tân ngữ (me) và chỉ sở hữu (my).",
      [
          S("Ba dạng của đại từ",
            "Chủ ngữ đứng trước động từ. Tân ngữ đứng sau động từ hoặc giới từ. Tính từ sở hữu đứng trước danh từ.",
            ["I – me – my", "you – you – your", "he – him – his · she – her – her", "it – it – its",
             "we – us – our · they – them – their"],
            [E("She likes him.", "Cô ấy thích anh ấy.", "him"),
             E("This is our house.", "Đây là nhà của chúng tôi.", "our"),
             E("Give it to me, please.", "Làm ơn đưa nó cho tôi.", "me")]),
          S("Sở hữu cách 's",
            "Với tên người hoặc danh từ chỉ người, thêm 's để nói “của ai”. Danh từ số nhiều tận cùng -s chỉ thêm dấu '.",
            ["Lan's bag = cái túi của Lan", "my mum's car = xe của mẹ tôi", "my parents' house = nhà của bố mẹ tôi"],
            [E("This is Tom's phone.", "Đây là điện thoại của Tom.", "Tom's"),
             E("My sister's name is Mai.", "Tên chị tôi là Mai.", "sister's")]),
      ],
      [M("Me am Lan.", "I am Lan.", "Đứng đầu câu làm chủ ngữ phải dùng I, không dùng me."),
       M("the bag of Lan", "Lan's bag", "Nói về đồ của một người, dùng 's tự nhiên hơn of."),
       M("It's name is Kiki.", "Its name is Kiki.", "its (của nó) không có dấu '. Còn it's là it is.")],
      [
          C("___ name is Nam. He is my friend.", "Tên cậu ấy là Nam. Cậu ấy là bạn tôi.",
            ["He", "His", "Him", "Her"], "His",
            "Trước danh từ name cần tính từ sở hữu. Nam là con trai nên dùng his."),
          C("I love my grandma. I visit ___ every Sunday.", "Tôi yêu bà. Chủ nhật nào tôi cũng thăm bà.",
            ["she", "her", "hers", "his"], "her",
            "Sau động từ visit cần tân ngữ. Bà là nữ nên dùng her."),
          C("We like ___ new teacher.", "Chúng tôi thích cô giáo mới của chúng tôi.",
            ["us", "our", "we", "ours"], "our",
            "Trước danh từ teacher cần tính từ sở hữu: our."),
          C("This is ___ bike.", "Đây là xe đạp của anh tôi.",
            ["my brother", "my brother's", "my brothers", "brother my"], "my brother's",
            "Thêm 's để nói “của anh tôi”."),
          F("Can you help ___?", "I", "Bạn giúp tôi được không?", ["me"],
            "Sau động từ help dùng tân ngữ me."),
          F("The dog is eating ___ food.", "it", "Con chó đang ăn thức ăn của nó.", ["its"],
            "its = của nó, không có dấu '."),
          F("This is ___ room.", "Mai", "Đây là phòng của Mai.", ["Mai's"],
            "Thêm 's sau tên người."),
          O("Họ là bạn của chúng tôi.", "They are our friends.", ["us"],
            "Trước danh từ friends dùng tính từ sở hữu our."),
          O("Mẹ tôi gọi cho tôi mỗi ngày.", "My mum calls me every day.", ["I"],
            "Sau động từ calls dùng tân ngữ me.", also=["Every day my mum calls me."]),
          O("Đây là áo khoác của bố tôi.", "This is my dad's jacket.", ["dads"],
            "Sở hữu cách: dad's (có dấu ')."),
      ]),

    L(3, "Mạo từ a, an, the", "a book · an apple · the sun",
      "Mạo từ đứng trước danh từ. a/an nghĩa là “một” (bất kỳ), còn the dùng khi người nghe biết đó là cái nào.",
      [
          S("a hay an?",
            "Dùng a/an với danh từ đếm được số ít. Chọn theo âm đầu khi đọc, không theo chữ cái: âm nguyên âm dùng an, còn lại dùng a.",
            ["a + phụ âm: a book, a cat, a university", "an + nguyên âm: an apple, an egg, an hour"],
            [E("I have an orange.", "Tôi có một quả cam.", "an"),
             E("She is a doctor.", "Cô ấy là bác sĩ.", "a"),
             E("I sleep for an hour after lunch.", "Tôi ngủ một tiếng sau bữa trưa.", "an")]),
          S("Khi nào dùng the?",
            "Dùng the khi nhắc lại thứ đã nói, khi chỉ có một (the sun, the moon), hoặc khi cả hai người đều biết là cái nào.",
            ["I have a dog. The dog is black.", "the sun · the sky · the door (cửa của phòng này)"],
            [E("Close the door, please.", "Làm ơn đóng cửa lại.", "the"),
             E("The sun is hot.", "Mặt trời nóng.", "The")]),
          S("Không dùng mạo từ",
            "Không dùng a/an với danh từ số nhiều hay danh từ không đếm được. Khi nói chung về một loại, thường không dùng the. Bữa ăn và môn thể thao cũng không có mạo từ.",
            ["I like cats. (mèo nói chung)", "She drinks water.", "have breakfast · play football"],
            [E("Dogs are friendly.", "Chó thì thân thiện."),
             E("We have lunch at twelve.", "Chúng tôi ăn trưa lúc mười hai giờ.")]),
      ],
      [M("She is teacher.", "She is a teacher.",
         "Nói nghề nghiệp phải có a/an. Tiếng Việt không cần “một” nhưng tiếng Anh thì cần."),
       M("an university", "a university", "university đọc bắt đầu bằng âm /j/ (gần giống “du”) nên dùng a.")],
      [
          C("I eat ___ egg every morning.", "Sáng nào tôi cũng ăn một quả trứng.", ["a", "an", "the", "some"], "an",
            "egg bắt đầu bằng âm nguyên âm nên dùng an."),
          C("My uncle is ___ actor.", "Chú tôi là diễn viên.", ["a", "an", "the", "these"], "an",
            "Nghề nghiệp cần a/an. actor bắt đầu bằng âm nguyên âm nên dùng an."),
          C("Look at ___ moon! It's beautiful.", "Nhìn mặt trăng kìa! Đẹp quá.", ["a", "an", "the", "these"], "the",
            "Chỉ có một mặt trăng nên dùng the."),
          C("I have a cat and a dog. ___ cat is white.", "Tôi có một con mèo và một con chó. Con mèo màu trắng.",
            ["A", "An", "The", "Some"], "The",
            "Con mèo đã được nhắc đến trước đó nên dùng the."),
          F("I need ___ umbrella.", "a / an", "Tôi cần một cái ô.", ["an"],
            "umbrella bắt đầu bằng âm nguyên âm nên dùng an."),
          F("Can you open ___ window, please?", "a / an / the", "Bạn mở cửa sổ giúp mình được không?", ["the"],
            "Cả hai người đều biết là cửa sổ nào nên dùng the."),
          F("He is ___ university student.", "a / an", "Anh ấy là sinh viên đại học.", ["a"],
            "university đọc bắt đầu bằng âm /j/ nên dùng a, dù chữ đầu là u."),
          O("Cô ấy có một quả táo.", "She has an apple.", ["a"],
            "apple bắt đầu bằng âm nguyên âm nên dùng an."),
          O("Mặt trời rất nóng.", "The sun is very hot.", ["A"],
            "Chỉ có một mặt trời nên dùng the."),
          O("Anh ấy là một người lái xe buýt.", "He is a bus driver.", ["an"],
            "bus bắt đầu bằng phụ âm nên dùng a."),
      ]),

    L(4, "Danh từ số nhiều", "cats · boxes · children",
      "Danh từ đếm được có hai dạng: số ít (một) và số nhiều (từ hai trở lên). Tiếng Việt chỉ thêm “những, các”, còn tiếng Anh đổi chính danh từ.",
      [
          S("Thêm -s, -es, -ies", "",
            ["Thường thêm -s: book → books, car → cars",
             "-s, -x, -sh, -ch, -o → thêm -es: box → boxes, watch → watches, potato → potatoes",
             "Phụ âm + y → -ies: baby → babies (nhưng boy → boys)",
             "-f / -fe → -ves: knife → knives, leaf → leaves"],
            [E("I have two brothers.", "Tôi có hai anh trai.", "brothers"),
             E("The boxes are heavy.", "Mấy cái hộp nặng.", "boxes"),
             E("Babies sleep a lot.", "Em bé ngủ nhiều.", "Babies")]),
          S("Số nhiều bất quy tắc", "Một số từ thông dụng đổi hẳn hình dạng, cần học thuộc.",
            ["man → men · woman → women", "child → children · person → people",
             "foot → feet · tooth → teeth · mouse → mice", "fish → fish · sheep → sheep"],
            [E("Three children are playing.", "Ba đứa trẻ đang chơi.", "children"),
             E("Many people live here.", "Nhiều người sống ở đây.", "people")]),
          S("Số nhiều đi với are", "Chủ ngữ số nhiều dùng are, these, those.",
            ["The apple is red. → The apples are red."],
            [E("My feet are cold.", "Chân tôi lạnh.", "feet")]),
      ],
      [M("two book", "two books",
         "Từ hai trở lên phải thêm -s. Tiếng Việt “hai quyển sách” không đổi từ, nhưng tiếng Anh thì có."),
       M("childs, peoples", "children, people", "Đây là từ bất quy tắc, không thêm -s.")],
      [
          C("I can see five ___.", "Tôi thấy năm cái hộp.", ["box", "boxs", "boxes", "boxies"], "boxes",
            "box tận cùng bằng -x nên thêm -es."),
          C("The baby has four ___.", "Em bé có bốn cái răng.", ["tooth", "tooths", "teeth", "teeths"], "teeth",
            "tooth là danh từ bất quy tắc: tooth → teeth."),
          C("How many ___ are in your class?", "Lớp bạn có bao nhiêu học sinh?",
            ["student", "students", "studentes", "a student"], "students",
            "Sau how many là danh từ số nhiều."),
          C("Those ___ are my teachers.", "Những người phụ nữ kia là giáo viên của tôi.",
            ["woman", "womans", "women", "womens"], "women",
            "woman là danh từ bất quy tắc: woman → women."),
          F("I have three ___.", "child", "Tôi có ba đứa con.", ["children"],
            "child → children (bất quy tắc)."),
          F("We need six ___ for the cake.", "egg", "Chúng ta cần sáu quả trứng để làm bánh.", ["eggs"],
            "Thường chỉ cần thêm -s."),
          F("The ___ are on the table.", "glass", "Mấy cái cốc ở trên bàn.", ["glasses"],
            "glass tận cùng bằng -s nên thêm -es."),
          O("Những quả táo này rất ngọt.", "These apples are very sweet.", ["apple"],
            "These đi với danh từ số nhiều apples."),
          O("Bàn chân của tôi to.", "My feet are big.", ["foot"],
            "foot → feet (bất quy tắc), đi với are."),
          O("Tôi thích những thành phố lớn.", "I like big cities.", ["city"],
            "city: phụ âm + y → cities."),
      ]),

    L(5, "This, that, these, those", "Chỉ người và vật gần, xa",
      "Dùng để chỉ vào người hoặc vật, giống “này” và “kia” trong tiếng Việt.",
      [
          S("Gần hay xa, một hay nhiều", "",
            ["Gần, số ít: this (cái này)", "Gần, số nhiều: these (những cái này)",
             "Xa, số ít: that (cái kia)", "Xa, số nhiều: those (những cái kia)"],
            [E("This is my bag.", "Đây là túi của tôi.", "This"),
             E("Those birds are beautiful.", "Những con chim kia đẹp quá.", "Those"),
             E("Are these your shoes?", "Đây có phải giày của bạn không?", "these")]),
          S("Hỏi và trả lời",
            "Hỏi đồ vật: What's this? / What are those? Trả lời dùng it (số ít) hoặc they (số nhiều). Giới thiệu người: This is…",
            ["What's this? – It's a pen.", "What are those? – They're keys."],
            [E("What's that? – It's a plane.", "Kia là gì? – Đó là máy bay.", "that"),
             E("This is my friend, Lan.", "Đây là bạn tôi, Lan.", "This")]),
      ],
      [M("This are my books.", "These are my books.", "Nhiều cái phải dùng these/those và are."),
       M("What's this? – This is a pen.", "What's this? – It's a pen.",
         "Câu trả lời thường dùng it, không lặp lại this.")],
      [
          C("___ are my parents over there.", "Kia là bố mẹ tôi ở đằng kia.", ["This", "That", "These", "Those"],
            "Those", "Ở xa (over there) và số nhiều (parents) nên dùng those."),
          C("___ book in my hand is very good.", "Quyển sách trên tay tôi rất hay.",
            ["This", "These", "Those", "That"], "This", "Ở gần (trên tay) và số ít nên dùng this."),
          C("What are ___? – They're my keys.", "Mấy cái này là gì? – Đó là chìa khoá của tôi.",
            ["this", "that", "these", "it"], "these", "Ở gần và số nhiều (are, keys) nên dùng these."),
          C("Is that your car? – Yes, ___ is.", "Kia có phải xe của bạn không? – Đúng rồi.",
            ["this", "it", "they", "these"], "it", "Trả lời dùng it cho một vật."),
          F("___ shoes are too small for me.", "this / these", "Đôi giày này quá chật với tôi.", ["These"],
            "shoes là số nhiều, ở gần nên dùng these."),
          F("Who is ___ man over there?", "this / that", "Người đàn ông ở đằng kia là ai?", ["that"],
            "Ở xa (over there), số ít nên dùng that."),
          F("Look at ___ flowers over there!", "that / those", "Nhìn những bông hoa đằng kia kìa!", ["those"],
            "Ở xa và số nhiều nên dùng those."),
          O("Đây là em trai tôi.", "This is my brother.", ["These"],
            "Giới thiệu một người: This is…"),
          O("Những quả chuối kia có ngon không?", "Are those bananas good?", ["that"],
            "Ở xa và số nhiều: those bananas."),
          O("Cái kia là gì?", "What is that?", ["those"], "Một vật ở xa: that."),
      ]),

    L(6, "There is, there are", "Có… · some · any",
      "Dùng để nói ở đâu đó “có” cái gì. Với nghĩa này, đừng dùng have.",
      [
          S("There is hay there are", "",
            ["There is + danh từ số ít / không đếm được", "There are + danh từ số nhiều", "Viết tắt: there's"],
            [E("There is a cat on the sofa.", "Có một con mèo trên ghế sofa.", "There is"),
             E("There are two parks near my house.", "Có hai công viên gần nhà tôi.", "There are"),
             E("There's some milk in the kitchen.", "Trong bếp có ít sữa.", "There's")]),
          S("Phủ định, câu hỏi, some và any",
            "Câu khẳng định dùng some. Câu phủ định và câu hỏi dùng any.",
            ["There aren't any eggs.", "Is there a bank near here? – Yes, there is.",
             "Are there any chairs? – No, there aren't.", "How many students are there?"],
            [E("There isn't any water.", "Không có chút nước nào.", "isn't any"),
             E("Are there any shops here?", "Ở đây có cửa hàng nào không?", "Are there any")]),
      ],
      [M("In my room have a bed.", "There is a bed in my room.",
         "Tiếng Việt nói “phòng tôi có…”, nhưng khi nói cái gì ở đâu, tiếng Anh dùng there is/are."),
       M("There are some milk.", "There is some milk.", "milk không đếm được nên dùng is.")],
      [
          C("There ___ three bedrooms in our house.", "Nhà chúng tôi có ba phòng ngủ.", ["is", "are", "am", "be"],
            "are", "three bedrooms là số nhiều nên dùng are."),
          C("There ___ a big tree in the garden.", "Trong vườn có một cái cây to.", ["is", "are", "have", "has"],
            "is", "a big tree là số ít nên dùng is."),
          C("There aren't ___ apples in the bag.", "Trong túi không có quả táo nào.", ["some", "any", "a", "an"],
            "any", "Câu phủ định dùng any."),
          C("Is there a hospital near here? – Yes, ___.", "Gần đây có bệnh viện không? – Có.",
            ["there is", "there are", "it is", "is there"], "there is",
            "Trả lời ngắn: Yes, there is."),
          F("___ a problem with my phone.", "there / be", "Điện thoại của tôi có vấn đề.", ["There is", "There's"],
            "a problem là số ít nên dùng there is."),
          F("How many people ___ in your family?", "there / be", "Gia đình bạn có bao nhiêu người?",
            ["are there"], "Câu hỏi: How many + danh từ số nhiều + are there…?"),
          F("There are ___ biscuits on the plate.", "some / any", "Có vài cái bánh quy trên đĩa.", ["some"],
            "Câu khẳng định dùng some."),
          O("Có một cái bút trên bàn.", "There is a pen on the table.", ["are"],
            "a pen là số ít nên dùng there is."),
          O("Lớp học có bao nhiêu cái ghế?", "How many chairs are there in the classroom?", ["is"],
            "chairs là số nhiều nên dùng are there."),
          O("Trong chai không có chút nước nào.", "There isn't any water in the bottle.", ["some"],
            "Câu phủ định dùng any."),
      ]),

    L(7, "Have got / has got", "Nói về thứ mình có",
      "Have got nghĩa là “có”: đồ vật, người thân, đặc điểm cơ thể. Hay dùng trong tiếng Anh Anh. Người Mỹ thường nói have với cùng nghĩa.",
      [
          S("have got hay has got", "",
            ["I / you / we / they + have got ('ve got)", "he / she / it + has got ('s got)"],
            [E("I've got a new phone.", "Tôi có điện thoại mới.", "'ve got"),
             E("She has got long hair.", "Cô ấy có mái tóc dài.", "has got"),
             E("We've got two cats.", "Chúng tôi có hai con mèo.", "'ve got")]),
          S("Phủ định và câu hỏi", "",
            ["I haven't got a car. · He hasn't got a bike.",
             "Have you got a pen? – Yes, I have. / No, I haven't.", "Has she got a brother? – Yes, she has."],
            [E("He hasn't got any money.", "Anh ấy không có tiền.", "hasn't got"),
             E("Have you got a pet?", "Bạn có nuôi thú cưng không?", "Have")]),
      ],
      [M("She have got a dog.", "She has got a dog.", "he / she / it dùng has got."),
       M("Have you got a pen? – Yes, I've got.", "Have you got a pen? – Yes, I have.",
         "Trả lời ngắn chỉ dùng have/has, không có got.")],
      [
          C("My brother ___ got blue eyes.", "Anh tôi có mắt xanh.", ["have", "has", "is", "are"], "has",
            "my brother là he nên dùng has got."),
          C("___ you got a bike?", "Bạn có xe đạp không?", ["Have", "Has", "Do", "Are"], "Have",
            "Câu hỏi với you: Have you got…?"),
          C("Has your mum got a car? – No, she ___.", "Mẹ bạn có ô tô không? – Không.",
            ["hasn't", "haven't", "isn't", "doesn't"], "hasn't", "Trả lời ngắn với she: No, she hasn't."),
          C("We ___ got any homework today.", "Hôm nay chúng tôi không có bài tập về nhà.",
            ["haven't", "hasn't", "aren't", "don't"], "haven't", "Phủ định với we: haven't got."),
          F("I ___ a cold.", "have got", "Tôi bị cảm.", ["have got", "'ve got"], "I đi với have got."),
          F("The cat ___ green eyes.", "have got", "Con mèo có mắt xanh lá.", ["has got", "'s got"],
            "the cat là it nên dùng has got."),
          F("They ___ a garden.", "not / have got", "Họ không có vườn.", ["haven't got", "have not got"],
            "Phủ định với they: haven't got."),
          O("Cô ấy có hai chị gái.", "She has got two sisters.", ["have"], "she đi với has got."),
          O("Bạn có từ điển không?", "Have you got a dictionary?", ["Has"], "Câu hỏi với you: Have you got…?"),
          O("Tôi không có thời gian.", "I haven't got time.", ["hasn't"], "Phủ định với I: haven't got."),
      ]),

    L(8, "Hiện tại đơn: khẳng định", "I work · She works",
      "Thì hiện tại đơn dùng cho thói quen, việc lặp lại hằng ngày và sự thật luôn đúng.",
      [
          S("Công thức", "",
            ["I / you / we / they + động từ nguyên mẫu", "he / she / it + động từ thêm -s/-es"],
            [E("I walk to school.", "Tôi đi bộ đến trường.", "walk"),
             E("My dad works in a hospital.", "Bố tôi làm việc ở bệnh viện.", "works"),
             E("Water boils at 100 degrees.", "Nước sôi ở 100 độ.", "boils")]),
          S("Cách thêm -s/-es", "",
            ["Thường thêm -s: play → plays, read → reads",
             "-s, -sh, -ch, -x, -o → thêm -es: watch → watches, go → goes, do → does",
             "Phụ âm + y → -ies: study → studies, fly → flies", "Đặc biệt: have → has"],
            [E("She goes to bed at ten.", "Cô ấy đi ngủ lúc mười giờ.", "goes"),
             E("He studies English every day.", "Cậu ấy học tiếng Anh mỗi ngày.", "studies"),
             E("Lan has breakfast at seven.", "Lan ăn sáng lúc bảy giờ.", "has")]),
          S("Dấu hiệu nhận biết",
            "Hay đi với every day, every week, on Mondays, in the morning, at the weekend và các trạng từ tần suất (bài 10).",
            [], [E("We play football on Sundays.", "Chủ nhật chúng tôi đá bóng.", "play")]),
      ],
      [M("She work in a bank.", "She works in a bank.",
         "Người Việt hay quên -s. Chủ ngữ là he, she, it hoặc một người, vật số ít thì động từ phải thêm -s."),
       M("He haves a car.", "He has a car.", "have đi với he/she/it là has.")],
      [
          C("My sister ___ TV every evening.", "Tối nào chị tôi cũng xem TV.",
            ["watch", "watches", "watchs", "watching"], "watches", "watch tận cùng -ch nên thêm -es."),
          C("They ___ in a big city.", "Họ sống ở một thành phố lớn.", ["live", "lives", "living", "is live"],
            "live", "they đi với động từ nguyên mẫu."),
          C("The sun ___ in the east.", "Mặt trời mọc ở hướng đông.", ["rise", "rises", "rising", "rised"],
            "rises", "Sự thật luôn đúng. the sun là it nên thêm -s."),
          C("Tom ___ two dogs.", "Tom có hai con chó.", ["have", "has", "haves", "having"], "has",
            "have đi với he/she/it là has."),
          F("My mum ___ dinner at 7 p.m.", "cook", "Mẹ tôi nấu bữa tối lúc 7 giờ.", ["cooks"],
            "my mum là she nên thêm -s."),
          F("He ___ to work by bus.", "go", "Anh ấy đi làm bằng xe buýt.", ["goes"], "go → goes."),
          F("The baby ___ a lot.", "cry", "Em bé khóc nhiều.", ["cries"], "Phụ âm + y → -ies: cry → cries."),
          O("Bố tôi uống cà phê mỗi sáng.", "My dad drinks coffee every morning.", ["drink"],
            "my dad là he nên dùng drinks.", also=["Every morning my dad drinks coffee."]),
          O("Chúng tôi học tiếng Anh vào thứ Hai.", "We study English on Mondays.", ["studies"],
            "we đi với động từ nguyên mẫu study.", also=["On Mondays we study English."]),
          O("Cô ấy dạy âm nhạc ở trường tôi.", "She teaches music at my school.", ["teach"],
            "teach tận cùng -ch nên thêm -es."),
      ]),

    L(9, "Hiện tại đơn: phủ định, câu hỏi", "don't · doesn't · Do…? · Does…?",
      "Muốn phủ định hoặc hỏi ở thì hiện tại đơn, ta mượn trợ động từ do/does. Động từ chính trở về nguyên mẫu.",
      [
          S("Phủ định", "",
            ["I / you / we / they + don't (do not) + động từ", "he / she / it + doesn't (does not) + động từ"],
            [E("I don't like milk.", "Tôi không thích sữa.", "don't"),
             E("She doesn't eat meat.", "Cô ấy không ăn thịt.", "doesn't")]),
          S("Câu hỏi Yes/No", "",
            ["Do + I / you / we / they + động từ…?", "Does + he / she / it + động từ…?",
             "Trả lời: Yes, I do. / No, she doesn't."],
            [E("Do you speak English?", "Bạn có nói tiếng Anh không?", "Do"),
             E("Does he play the guitar? – Yes, he does.", "Anh ấy có chơi đàn ghi-ta không? – Có.", "Does")]),
          S("Câu hỏi có từ để hỏi", "",
            ["What / Where / When + do/does + chủ ngữ + động từ?"],
            [E("Where do you live?", "Bạn sống ở đâu?", "do"),
             E("What time does the film start?", "Mấy giờ phim bắt đầu?", "does")]),
      ],
      [M("She doesn't likes tea.", "She doesn't like tea.", "Đã có doesn't thì động từ không thêm -s nữa."),
       M("You like music?", "Do you like music?",
         "Tiếng Việt chỉ cần lên giọng, còn tiếng Anh cần do/does ở đầu câu."),
       M("He don't know.", "He doesn't know.", "he / she / it dùng doesn't.")],
      [
          C("My brother ___ like vegetables.", "Anh tôi không thích rau.", ["don't", "doesn't", "isn't", "not"],
            "doesn't", "my brother là he nên dùng doesn't."),
          C("___ your parents work on Saturdays?", "Bố mẹ bạn có làm việc vào thứ Bảy không?",
            ["Do", "Does", "Are", "Is"], "Do", "your parents là they nên dùng Do."),
          C("Does she ___ near here?", "Cô ấy có sống gần đây không?", ["live", "lives", "living", "lived"],
            "live", "Sau does, động từ ở dạng nguyên mẫu."),
          C("Do you have a pen? – No, I ___.", "Bạn có bút không? – Không.",
            ["don't", "doesn't", "haven't", "am not"], "don't", "Hỏi bằng Do thì trả lời bằng do/don't."),
          F("We ___ TV in the morning.", "not / watch", "Buổi sáng chúng tôi không xem TV.",
            ["don't watch", "do not watch"], "we đi với don't + động từ nguyên mẫu."),
          F("___ Lan go to school by bike?", "do / does", "Lan có đi học bằng xe đạp không?", ["Does"],
            "Lan là she nên dùng Does."),
          F("Where ___ you buy your clothes?", "do / does", "Bạn mua quần áo ở đâu?", ["do"],
            "you đi với do."),
          O("Bố tôi không uống trà.", "My dad doesn't drink tea.", ["drinks"],
            "Sau doesn't, động từ ở dạng nguyên mẫu."),
          O("Bạn có thích chó không?", "Do you like dogs?", ["Does"], "you đi với Do."),
          O("Cô ấy làm việc ở đâu?", "Where does she work?", ["works"],
            "Sau does, động từ ở dạng nguyên mẫu."),
      ]),

    L(10, "Trạng từ tần suất", "always · often · never",
      "Cho biết một việc xảy ra thường xuyên đến mức nào. Hay dùng với thì hiện tại đơn.",
      [
          S("Mức độ", "",
            ["always: luôn luôn (100%)", "usually: thường (80%)", "often: hay (60%)",
             "sometimes: thỉnh thoảng (40%)", "never: không bao giờ (0%)"],
            [E("I always brush my teeth before bed.", "Tôi luôn đánh răng trước khi ngủ.", "always"),
             E("We sometimes eat out.", "Thỉnh thoảng chúng tôi đi ăn ngoài.", "sometimes")]),
          S("Vị trí trong câu", "Đứng trước động từ thường, nhưng đứng sau động từ to be.",
            ["She often reads books. (trước động từ thường)", "He is never late. (sau be)"],
            [E("My dad usually drives to work.", "Bố tôi thường lái xe đi làm.", "usually"),
             E("They are always happy.", "Họ lúc nào cũng vui vẻ.", "always")]),
          S("Hỏi tần suất", "", ["How often do you…? – Every day. / Twice a week."],
            [E("How often do you go swimming?", "Bạn đi bơi bao lâu một lần?", "How often")]),
      ],
      [M("I go always to school by bus.", "I always go to school by bus.",
         "Trạng từ tần suất đứng trước động từ thường."),
       M("She never is late.", "She is never late.", "Với be, trạng từ đứng sau."),
       M("I don't never eat fish.", "I never eat fish.", "never đã mang nghĩa phủ định, không thêm don't.")],
      [
          C("Tom is ___ late for class. He is never on time.",
            "Tom luôn đi học muộn. Cậu ấy chẳng bao giờ đúng giờ.", ["always", "never", "sometimes", "usually"],
            "always", "Chẳng bao giờ đúng giờ nghĩa là lúc nào cũng muộn: always."),
          C("I ___ coffee. I don't like it.", "Tôi không bao giờ uống cà phê. Tôi không thích nó.",
            ["always drink", "never drink", "drink never", "often drink"], "never drink",
            "never đứng trước động từ thường."),
          C("My grandparents ___ visit us on Sundays.", "Ông bà tôi thường đến thăm chúng tôi vào Chủ nhật.",
            ["usually", "never", "are usually", "usual"], "usually",
            "usually đứng trước động từ thường visit."),
          C("How ___ do you play tennis? – Twice a week.", "Bạn chơi quần vợt bao lâu một lần? – Hai lần một tuần.",
            ["much", "many", "often", "long"], "often", "Hỏi tần suất: How often…?"),
          F("He ___ breakfast. He's always in a hurry.", "never / have",
            "Anh ấy không bao giờ ăn sáng. Anh ấy lúc nào cũng vội.", ["never has"],
            "never đứng trước động từ. he đi với has."),
          F("We ___ at home on Monday evenings.", "usually / be", "Tối thứ Hai chúng tôi thường ở nhà.",
            ["are usually", "'re usually"], "Với be, trạng từ đứng sau: are usually."),
          F("I ___ my bed in the morning.", "always / make", "Tôi luôn dọn giường vào buổi sáng.",
            ["always make"], "always đứng trước động từ thường."),
          O("Cô ấy thường đi bộ đến trường.", "She usually walks to school.", ["walk"],
            "usually đứng trước động từ. she đi với walks.", also=["Usually she walks to school."]),
          O("Tôi không bao giờ ăn thịt.", "I never eat meat.", ["don't"],
            "never đã mang nghĩa phủ định."),
          O("Bố mẹ tôi luôn bận rộn.", "My parents are always busy.", ["is"],
            "Với be, always đứng sau are."),
      ]),

    L(11, "Can / can't", "Khả năng · xin phép · nhờ vả",
      "Can nghĩa là “có thể”. Dùng để nói ai biết làm gì, để xin phép và để nhờ người khác.",
      [
          S("Công thức", "can giống nhau với mọi chủ ngữ. Sau can là động từ nguyên mẫu, không có to.",
            ["Chủ ngữ + can / can't (cannot) + động từ", "Can + chủ ngữ + động từ? – Yes, I can. / No, I can't."],
            [E("I can swim.", "Tôi biết bơi.", "can"),
             E("My grandma can't use a computer.", "Bà tôi không biết dùng máy tính.", "can't"),
             E("Can your brother drive?", "Anh bạn có biết lái xe không?", "Can")]),
          S("Xin phép và nhờ vả", "",
            ["Xin phép: Can I open the window?", "Nhờ vả: Can you help me, please?"],
            [E("Can I sit here?", "Tôi ngồi đây được không?", "Can I"),
             E("Can you say that again, please?", "Bạn nói lại được không?", "Can you")]),
      ],
      [M("She cans dance.", "She can dance.", "can không thêm -s."),
       M("I can to speak English.", "I can speak English.", "Sau can không có to."),
       M("Do you can swim?", "Can you swim?", "Câu hỏi đưa can lên đầu, không dùng do.")],
      [
          C("Fish ___ swim, but they can't walk.", "Cá biết bơi, nhưng chúng không biết đi.",
            ["can", "can't", "cans", "can to"], "can", "Cá có khả năng bơi: can + động từ nguyên mẫu."),
          C("My little brother is two. He ___ read yet.", "Em trai tôi mới hai tuổi. Em ấy chưa biết đọc.",
            ["can", "can't", "cans", "doesn't can"], "can't", "Chưa biết làm gì: can't."),
          C("___ I use your phone, please?", "Cho tôi dùng điện thoại của bạn được không?",
            ["Can", "Do", "Am", "Does"], "Can", "Xin phép: Can I…?"),
          C("Can you play the piano? – Yes, I ___.", "Bạn biết chơi piano không? – Có.",
            ["can", "do", "am", "play"], "can", "Hỏi bằng Can thì trả lời bằng can."),
          F("She ___ very well.", "can / sing", "Cô ấy hát rất hay.", ["can sing"],
            "can + động từ nguyên mẫu."),
          F("I ___ my keys.", "not / can / find", "Tôi không tìm thấy chìa khoá.",
            ["can't find", "cannot find", "can not find"], "can't + động từ nguyên mẫu."),
          F("___ speak French?", "you / can", "Bạn có biết nói tiếng Pháp không?", ["Can you"],
            "Câu hỏi đưa can lên trước chủ ngữ."),
          O("Ngày mai tôi có thể đến.", "I can come tomorrow.", ["to"],
            "Sau can không có to.", also=["Tomorrow I can come."]),
          O("Bạn đóng cửa giúp tôi được không?", "Can you close the door?", ["Do"], "Nhờ vả: Can you…?"),
          O("Anh ấy không biết nấu ăn.", "He can't cook.", ["cans"], "can không thêm -s."),
      ]),

    L(12, "Hiện tại tiếp diễn", "am / is / are + V-ing",
      "Dùng cho việc đang diễn ra ngay lúc nói, hoặc quanh thời điểm hiện tại.",
      [
          S("Công thức", "",
            ["Chủ ngữ + am / is / are + động từ-ing", "Phủ định: I'm not reading. · She isn't sleeping.",
             "Câu hỏi: Are you listening? – Yes, I am."],
            [E("I am reading a book.", "Tôi đang đọc sách.", "am reading"),
             E("It's raining now.", "Bây giờ trời đang mưa.", "raining"),
             E("Are they playing football?", "Họ đang đá bóng à?", "playing")]),
          S("Cách thêm -ing", "",
            ["Thường: read → reading, play → playing", "Tận cùng -e thì bỏ e: write → writing, make → making",
             "Từ ngắn kết thúc bằng nguyên âm + phụ âm thì gấp đôi phụ âm: run → running, swim → swimming, sit → sitting",
             "-ie → -ying: lie → lying"],
            [E("The children are swimming.", "Bọn trẻ đang bơi.", "swimming"),
             E("She is making a cake.", "Cô ấy đang làm bánh.", "making")]),
          S("So với hiện tại đơn",
            "Hiện tại đơn: việc thường làm. Hiện tại tiếp diễn: việc đang làm bây giờ. Dấu hiệu: now, right now, at the moment, Look!, Listen!",
            ["He usually walks to school, but today he is taking the bus."],
            [E("Look! The baby is sleeping.", "Nhìn kìa! Em bé đang ngủ.", "is sleeping")]),
      ],
      [M("I reading now.", "I am reading now.", "Không được bỏ am/is/are."),
       M("She is write a letter.", "She is writing a letter.", "Sau be phải là dạng -ing."),
       M("I am liking this song.", "I like this song.",
         "Những động từ chỉ cảm xúc, suy nghĩ (like, love, know, want) thường không dùng tiếp diễn.")],
      [
          C("Be quiet! The baby ___.", "Im lặng nào! Em bé đang ngủ.",
            ["sleeps", "is sleeping", "sleeping", "are sleeping"], "is sleeping",
            "Việc đang diễn ra: is + V-ing."),
          C("Listen! Someone ___ at the door.", "Nghe kìa! Có ai đang gõ cửa.",
            ["knocks", "is knocking", "knocking", "knock"], "is knocking", "Listen! là dấu hiệu tiếp diễn."),
          C("I ___ to school every day.", "Ngày nào tôi cũng đi bộ đến trường.",
            ["walk", "am walking", "walking", "walks"], "walk",
            "every day là thói quen nên dùng hiện tại đơn."),
          C("___ you watching TV? – No, I'm not.", "Bạn có đang xem TV không? – Không.",
            ["Do", "Are", "Is", "Does"], "Are", "Câu hỏi tiếp diễn với you: Are you + V-ing?"),
          F("They ___ in the park now.", "run", "Bây giờ họ đang chạy trong công viên.",
            ["are running", "'re running"], "run → running (gấp đôi n)."),
          F("She ___ a letter to her friend.", "write", "Cô ấy đang viết thư cho bạn.",
            ["is writing", "'s writing"], "write → writing (bỏ e)."),
          F("I ___ my homework at the moment.", "not / do", "Lúc này tôi không làm bài tập.",
            ["am not doing", "'m not doing"], "Phủ định: am not + V-ing."),
          O("Bố tôi đang rửa xe.", "My dad is washing the car.", ["washes"], "Việc đang diễn ra: is washing."),
          O("Bạn đang làm gì vậy?", "What are you doing?", ["do"], "Câu hỏi: What are you doing?"),
          O("Hôm nay trời không mưa.", "It isn't raining today.", ["rains"], "Phủ định: isn't + V-ing.", also=["Today it isn't raining."]),
      ]),

    L(13, "Câu hỏi Wh-", "What · Where · When · Who · Why · How",
      "Từ để hỏi đứng đầu câu, sau đó là trợ động từ (be, do, does, can) rồi mới đến chủ ngữ.",
      [
          S("Các từ để hỏi", "",
            ["What = cái gì · Where = ở đâu · When = khi nào", "Who = ai · Why = tại sao (trả lời Because…)",
             "How = như thế nào · How old = bao nhiêu tuổi",
             "How many + danh từ số nhiều · How much + danh từ không đếm được, giá tiền"],
            [E("Where is the station?", "Nhà ga ở đâu?", "Where"),
             E("Why are you sad? – Because I lost my bag.", "Sao bạn buồn? – Vì tôi làm mất túi.", "Why"),
             E("How much is this shirt?", "Cái áo này giá bao nhiêu?", "How much")]),
          S("Trật tự câu hỏi", "",
            ["Từ để hỏi + be + chủ ngữ: Where is my phone?",
             "Từ để hỏi + do/does + chủ ngữ + động từ: What do you want?",
             "Từ để hỏi + can + chủ ngữ + động từ: When can you come?"],
            [E("What time do you get up?", "Bạn dậy lúc mấy giờ?", "What time"),
             E("Who is your best friend?", "Bạn thân nhất của bạn là ai?", "Who")]),
      ],
      [M("Where you live?", "Where do you live?", "Câu hỏi cần trợ động từ do/does trước chủ ngữ."),
       M("How many money have you got?", "How much money have you got?",
         "money không đếm được nên dùng how much."),
       M("What your name is?", "What is your name?", "Động từ be đứng trước chủ ngữ.")],
      [
          C("___ is your birthday? – In May.", "Sinh nhật bạn khi nào? – Tháng Năm.",
            ["What", "Where", "When", "Who"], "When", "Hỏi thời gian: When."),
          C("___ brothers and sisters have you got?", "Bạn có bao nhiêu anh chị em?",
            ["How much", "How many", "How old", "How often"], "How many",
            "brothers and sisters đếm được, số nhiều: How many."),
          C("___ do you go to school? – By bus.", "Bạn đi học bằng gì? – Bằng xe buýt.",
            ["What", "How", "Who", "Why"], "How", "Hỏi cách thức, phương tiện: How."),
          C("Where ___ your parents work?", "Bố mẹ bạn làm việc ở đâu?", ["do", "does", "are", "is"], "do",
            "your parents là they nên dùng do."),
          F("___ old is your sister?", "how / what", "Chị bạn bao nhiêu tuổi?", ["How"], "Hỏi tuổi: How old…?"),
          F("___ is that man? – He's my uncle.", "who / what", "Người đàn ông đó là ai? – Chú tôi.", ["Who"],
            "Hỏi về người: Who."),
          F("___ are you crying? – Because I'm sad.", "why / when", "Sao bạn khóc? – Vì tôi buồn.", ["Why"],
            "Hỏi lý do: Why. Trả lời: Because…"),
          O("Bạn sống ở đâu?", "Where do you live?", ["does"], "you đi với do."),
          O("Bạn thích màu gì?", "What colour do you like?", ["are"], "What + danh từ + do you…?"),
          O("Quyển sách này giá bao nhiêu?", "How much is this book?", ["many"], "Hỏi giá: How much."),
      ]),

    L(14, "Giới từ thời gian, nơi chốn", "in · on · at · under · next to",
      "Giới từ đứng trước danh từ để chỉ thời gian (lúc nào) hoặc nơi chốn (ở đâu).",
      [
          S("in, on, at chỉ thời gian", "",
            ["at + giờ: at 7 o'clock, at night, at the weekend", "on + ngày, thứ: on Monday, on 2nd May, on my birthday",
             "in + tháng, năm, mùa, buổi: in June, in 2025, in summer, in the morning"],
            [E("The class starts at eight.", "Lớp học bắt đầu lúc tám giờ.", "at"),
             E("My birthday is in October.", "Sinh nhật tôi vào tháng Mười.", "in"),
             E("We go swimming on Saturdays.", "Thứ Bảy chúng tôi đi bơi.", "on")]),
          S("in, on, at chỉ nơi chốn", "",
            ["in: bên trong (in the box, in Hanoi)", "on: trên bề mặt (on the table, on the wall)",
             "at: tại một điểm (at home, at school, at the bus stop)"],
            [E("The keys are in my bag.", "Chìa khoá ở trong túi tôi.", "in"),
             E("There's a picture on the wall.", "Có một bức tranh trên tường.", "on"),
             E("She is at work.", "Cô ấy đang ở chỗ làm.", "at")]),
          S("Vị trí khác", "",
            ["under (dưới) · next to (bên cạnh) · behind (phía sau)",
             "in front of (phía trước) · between (ở giữa) · opposite (đối diện)"],
            [E("The cat is under the bed.", "Con mèo ở dưới gầm giường.", "under"),
             E("The bank is between the school and the park.", "Ngân hàng ở giữa trường học và công viên.",
               "between")]),
      ],
      [M("in Monday", "on Monday", "Thứ trong tuần dùng on."),
       M("at the morning", "in the morning", "Buổi sáng, chiều, tối dùng in. Riêng ban đêm là at night."),
       M("in home", "at home", "Ở nhà là at home.")],
      [
          C("The shop opens ___ 9 a.m.", "Cửa hàng mở cửa lúc 9 giờ sáng.", ["in", "on", "at", "to"], "at",
            "Giờ cụ thể dùng at."),
          C("We have English ___ Tuesday.", "Chúng tôi có tiết tiếng Anh vào thứ Ba.", ["in", "on", "at", "by"],
            "on", "Thứ trong tuần dùng on."),
          C("It is very hot here ___ July.", "Ở đây tháng Bảy rất nóng.", ["in", "on", "at", "of"], "in",
            "Tháng dùng in."),
          C("The ball is ___ the box.", "Quả bóng ở dưới cái hộp.", ["under", "on", "in", "at"], "under",
            "Ở dưới: under."),
          F("My dad is ___ work now.", "in / on / at", "Bây giờ bố tôi đang ở chỗ làm.", ["at"], "at work = ở chỗ làm."),
          F("There's a clock ___ the wall.", "in / on / at", "Có một cái đồng hồ trên tường.", ["on"],
            "Trên bề mặt (tường) dùng on."),
          F("The bus stop is ___ the bank.", "next to / opposite", "Trạm xe buýt ở đối diện ngân hàng.",
            ["opposite"], "Đối diện: opposite."),
          O("Tôi dậy lúc sáu giờ.", "I get up at six o'clock.", ["in"], "Giờ cụ thể dùng at.", also=["At six o'clock I get up."]),
          O("Con chó đang ngủ dưới gầm bàn.", "The dog is sleeping under the table.", ["on"], "Ở dưới: under."),
          O("Sinh nhật tôi vào tháng Mười Hai.", "My birthday is in December.", ["on"], "Tháng dùng in."),
      ]),

    L(15, "Quá khứ đơn", "was · were · -ed · went",
      "Dùng cho việc đã xảy ra và đã kết thúc trong quá khứ. Hay đi với yesterday, last week, ago, in 2020.",
      [
          S("was / were", "",
            ["I / he / she / it + was", "you / we / they + were", "Phủ định: wasn't, weren't · Câu hỏi: Were you…?"],
            [E("I was tired yesterday.", "Hôm qua tôi mệt.", "was"),
             E("We were at the beach last summer.", "Hè năm ngoái chúng tôi ở bãi biển.", "were"),
             E("Was the film good?", "Phim có hay không?", "Was")]),
          S("Động từ có quy tắc: thêm -ed", "Dạng quá khứ giống nhau với mọi chủ ngữ.",
            ["Thường thêm -ed: play → played, watch → watched", "Tận cùng -e thì thêm -d: live → lived",
             "Phụ âm + y → -ied: study → studied", "Gấp đôi phụ âm: stop → stopped"],
            [E("I watched a film last night.", "Tối qua tôi xem một bộ phim.", "watched"),
             E("She studied hard for the test.", "Cô ấy đã học chăm cho bài kiểm tra.", "studied")]),
          S("Động từ bất quy tắc thường gặp", "",
            ["go → went · have → had · do → did", "see → saw · eat → ate · buy → bought",
             "come → came · get → got · make → made"],
            [E("We went to Da Nang last year.", "Năm ngoái chúng tôi đi Đà Nẵng.", "went"),
             E("He bought a new bike.", "Anh ấy đã mua xe đạp mới.", "bought")]),
          S("Phủ định và câu hỏi", "Dùng did cho mọi chủ ngữ. Sau did, động từ trở về nguyên mẫu.",
            ["didn't + động từ nguyên mẫu: I didn't go.", "Did + chủ ngữ + động từ? – Yes, I did. / No, I didn't."],
            [E("I didn't see him.", "Tôi đã không gặp anh ấy.", "didn't"),
             E("Did you have breakfast this morning?", "Sáng nay bạn có ăn sáng không?", "Did")]),
      ],
      [M("I goed to school.", "I went to school.", "go là động từ bất quy tắc: go → went."),
       M("Did you saw it?", "Did you see it?", "Đã có did thì động từ trở về nguyên mẫu."),
       M("Yesterday I go to the park.", "Yesterday I went to the park.",
         "Tiếng Việt không đổi động từ theo thời gian, chỉ thêm “hôm qua, đã”. Tiếng Anh phải đổi động từ sang quá khứ.")],
      [
          C("We ___ at home last night.", "Tối qua chúng tôi ở nhà.", ["was", "were", "are", "be"], "were",
            "Quá khứ, we đi với were."),
          C("She ___ a new dress yesterday.", "Hôm qua cô ấy mua một chiếc váy mới.",
            ["buy", "buys", "bought", "buyed"], "bought", "buy là động từ bất quy tắc: buy → bought."),
          C("___ you go to school yesterday?", "Hôm qua bạn có đi học không?", ["Do", "Did", "Were", "Was"], "Did",
            "Câu hỏi quá khứ với động từ thường: Did."),
          C("I didn't ___ TV last night.", "Tối qua tôi không xem TV.",
            ["watch", "watched", "watching", "watches"], "watch", "Sau didn't, động từ ở dạng nguyên mẫu."),
          F("My grandparents ___ in a small village.", "live", "Ông bà tôi đã từng sống ở một ngôi làng nhỏ.",
            ["lived"], "Tận cùng -e thì chỉ thêm -d."),
          F("I ___ my friends last Sunday.", "see", "Chủ nhật tuần trước tôi gặp bạn bè.", ["saw"],
            "see là động từ bất quy tắc: see → saw."),
          F("The test ___ difficult.", "not / be", "Bài kiểm tra không khó.", ["wasn't", "was not"],
            "the test là it nên dùng wasn't."),
          O("Hôm qua tôi đã đi chợ.", "I went to the market yesterday.", ["go"], "go → went.", also=["Yesterday I went to the market."]),
          O("Bạn đã làm gì vào cuối tuần trước?", "What did you do last weekend?", ["does"],
            "Câu hỏi quá khứ: What did you do…?"),
          O("Họ không đến bữa tiệc.", "They didn't come to the party.", ["came"],
            "Sau didn't, động từ ở dạng nguyên mẫu."),
      ]),
]


import grammar_a2, grammar_b1, grammar_b2, grammar_c1, grammar_c2  # noqa: E402

LESSONS = A1 + grammar_a2.LESSONS + grammar_b1.LESSONS + grammar_b2.LESSONS + grammar_c1.LESSONS + grammar_c2.LESSONS


def _place_word_order(lessons):
    """Put the word order lessons (grammar_structure.py) after the lesson named in PLACE, then number each
    level's lessons in list order. Ids never change, so saved scores stay with their lesson."""
    import grammar_structure
    out = list(lessons)
    for new in grammar_structure.LESSONS:
        after = grammar_structure.PLACE[new["id"]]
        if after is None:
            i = next(k for k, l in enumerate(out) if l["level"] == new["level"])
        else:
            i = next(k for k, l in enumerate(out) if l["id"] == after) + 1
        out.insert(i, new)
    count = {}
    for lesson in out:
        count[lesson["level"]] = count.get(lesson["level"], 0) + 1
        lesson["order"] = count[lesson["level"]]
    return out


LESSONS = _place_word_order(LESSONS)


def T(time, name, en, level, formula, use, example, example_vi, lesson=""):
    return {"id": en.lower().replace(" ", "-"), "time": time, "name": name, "en": en, "level": level,
            "lessonId": lesson, "formula": formula, "use": use, "example": example, "exampleVi": example_vi}


TENSES = [
    T("Hiện tại", "Hiện tại đơn", "Present simple", "A1", "S + V(s/es)",
      "Thói quen, việc lặp lại, sự thật luôn đúng.", "She works in a bank.", "Cô ấy làm việc ở ngân hàng.",
      "a1-g08"),
    T("Hiện tại", "Hiện tại tiếp diễn", "Present continuous", "A1", "S + am/is/are + V-ing",
      "Việc đang diễn ra lúc nói hoặc quanh thời điểm hiện tại.", "They are playing football now.",
      "Bây giờ họ đang đá bóng.", "a1-g12"),
    T("Hiện tại", "Hiện tại hoàn thành", "Present perfect", "A2", "S + have/has + V3",
      "Trải nghiệm, việc vừa xong, việc kéo dài từ quá khứ đến nay.", "I have visited Hue twice.",
      "Tôi đã đến Huế hai lần.", "a2-g04"),
    T("Hiện tại", "Hiện tại hoàn thành tiếp diễn", "Present perfect continuous", "B1", "S + have/has been + V-ing",
      "Việc bắt đầu trong quá khứ, vẫn đang tiếp tục, nhấn mạnh quá trình.", "I have been waiting for an hour.",
      "Tôi đã đợi suốt một tiếng rồi.", "b1-g01"),
    T("Quá khứ", "Quá khứ đơn", "Past simple", "A1", "S + V2 / V-ed",
      "Việc đã xảy ra và kết thúc trong quá khứ.", "We went to the beach last summer.",
      "Hè năm ngoái chúng tôi đi biển.", "a1-g15"),
    T("Quá khứ", "Quá khứ tiếp diễn", "Past continuous", "A2", "S + was/were + V-ing",
      "Việc đang diễn ra tại một thời điểm trong quá khứ.", "I was sleeping when you called.",
      "Tôi đang ngủ thì bạn gọi.", "a2-g02"),
    T("Quá khứ", "Quá khứ hoàn thành", "Past perfect", "B1", "S + had + V3",
      "Việc xảy ra trước một việc khác trong quá khứ.", "When we arrived, the train had left.",
      "Khi chúng tôi đến thì tàu đã chạy rồi.", "b1-g02"),
    T("Quá khứ", "Quá khứ hoàn thành tiếp diễn", "Past perfect continuous", "B2", "S + had been + V-ing",
      "Việc kéo dài cho đến một thời điểm trong quá khứ.", "She was tired because she had been running.",
      "Cô ấy mệt vì đã chạy suốt.", "b2-g01"),
    T("Tương lai", "Tương lai đơn", "Future simple", "A2", "S + will + V",
      "Quyết định ngay lúc nói, dự đoán, lời hứa.", "I will call you tomorrow.", "Mai tôi sẽ gọi cho bạn.", "a2-g03"),
    T("Tương lai", "Tương lai tiếp diễn", "Future continuous", "B1", "S + will be + V-ing",
      "Việc sẽ đang diễn ra tại một thời điểm trong tương lai.", "This time tomorrow, I will be flying to Tokyo.",
      "Giờ này ngày mai tôi đang bay đến Tokyo.", "b1-g03"),
    T("Tương lai", "Tương lai hoàn thành", "Future perfect", "B2", "S + will have + V3",
      "Việc sẽ xong trước một thời điểm trong tương lai.", "By 2030, I will have finished university.",
      "Đến năm 2030, tôi sẽ học xong đại học.", "b2-g02"),
    T("Tương lai", "Tương lai hoàn thành tiếp diễn", "Future perfect continuous", "B2",
      "S + will have been + V-ing", "Việc kéo dài đến một thời điểm trong tương lai, nhấn mạnh quãng thời gian.",
      "By June, I will have been working here for five years.", "Đến tháng Sáu, tôi sẽ làm ở đây được năm năm.", "b2-g02"),
]

# Levels without lessons yet: shown in the Grammar tab as "đang được soạn" with the lessons to come.
PLANNED = {}


def tokens(sentence):
    return sentence.split()


def check():
    seen_ids = set()
    problems = []
    for lesson in LESSONS:
        lid = lesson["id"]
        kinds = [e["type"] for e in lesson["exercises"]]
        if (kinds.count("choice"), kinds.count("fill"), kinds.count("order")) != (4, 3, 3):
            problems.append(f"{lid}: needs 4 choice, 3 fill, 3 order, has {kinds}")
        for s in lesson["sections"]:
            for ex in s["examples"]:
                if ex["highlight"] and ex["highlight"] not in ex["en"]:
                    problems.append(f"{lid}: highlight '{ex['highlight']}' not in '{ex['en']}'")
        for e in lesson["exercises"]:
            eid = e["id"]
            if eid in seen_ids:
                problems.append(f"duplicate id {eid}")
            seen_ids.add(eid)
            if not e["vi"] or not e["explain"]:
                problems.append(f"{eid}: missing vi/explain")
            if e["type"] in ("choice", "fill"):
                if e["prompt"].count(BLANK) != 1:
                    problems.append(f"{eid}: prompt needs exactly one blank")
            if e["type"] == "choice":
                opts = e["options"]
                if len(opts) != 4 or len({o.lower() for o in opts}) != 4:
                    problems.append(f"{eid}: needs 4 different options")
                if e["answers"][0] not in opts:
                    problems.append(f"{eid}: answer not in options")
            if e["type"] == "fill" and not e["cue"]:
                problems.append(f"{eid}: fill needs a cue")
            if e["type"] == "order":
                words = tokens(e["answers"][0])
                extra = e["tiles"][len(words):]
                if len(words) < 3:
                    problems.append(f"{eid}: sentence too short")
                for x in extra:
                    if x in words:
                        problems.append(f"{eid}: extra tile '{x}' is also in the answer")
                if not re.search(r"[.?!]$", words[-1]):
                    problems.append(f"{eid}: sentence must end with . ? or !")
                # Other accepted orders must use exactly the same tiles (the app ignores case and punctuation).
                loose = lambda t: sorted(re.sub(r"[.,!?;:]", "", t.lower()).split())
                for alt in e["answers"][1:]:
                    if loose(alt) != loose(e["answers"][0]):
                        problems.append(f"{eid}: other order '{alt}' does not use the same tiles")
            if BLANK in e["sentence"]:
                problems.append(f"{eid}: sentence still has a blank")
    for t in TENSES:
        if t["lessonId"] and t["lessonId"] not in {l["id"] for l in LESSONS}:
            problems.append(f"tense {t['id']}: unknown lesson {t['lessonId']}")
    return problems


def attach_notes():
    """Why each wrong option of a choice exercise is wrong (data/explain/grammar-*.txt)."""
    notes, problems = explain_notes.load("grammar-*.txt")
    choices = [e for l in LESSONS for e in l["exercises"] if e["type"] == "choice"]
    return problems + explain_notes.attach(notes, [(e["id"], e, e["options"].index(e["answers"][0])) for e in choices])


def main():
    problems = check() or attach_notes()
    if problems:
        print("\n".join(problems))
        return 1
    bundle = {
        "version": 1,
        "lessons": LESSONS,
        "tenses": TENSES,
        "planned": [{"level": k, "items": v} for k, v in PLANNED.items()],
    }
    OUT.write_text(json.dumps(bundle, ensure_ascii=False, indent=1), encoding="utf-8")
    n_ex = sum(len(l["exercises"]) for l in LESSONS)
    print(f"OK: {len(LESSONS)} lessons, {n_ex} exercises, {len(TENSES)} tenses -> {OUT.relative_to(ROOT)}")
    return 0


def audio_texts():
    """Every English sentence the grammar screens can play aloud."""
    texts = []
    for lesson in LESSONS:
        for s in lesson["sections"]:
            texts += [e["en"] for e in s["examples"]]
        texts += [m["right"] for m in lesson["mistakes"]]
        texts += [e["sentence"] for e in lesson["exercises"]]
    texts += [t["example"] for t in TENSES]
    return list(dict.fromkeys(t.strip() for t in texts))


if __name__ == "__main__":
    sys.exit(main())
