-- Liên Hoa HSK: curated HSK 1 starter batch (25 words), original example sentences.
-- Idempotent: skips existing rows for this curriculum/level/word.
insert into public.vocabulary
  (curriculum_version_id, hsk_level, hanzi, pinyin, meaning_vi, meaning_en, word_type,
   example_zh, example_pinyin, example_vi, is_published)
select cv.id, 1, seed.hanzi, seed.pinyin, seed.meaning_vi, seed.meaning_en, seed.word_type,
       seed.example_zh, seed.example_pinyin, seed.example_vi, true
from public.curriculum_versions cv
cross join (values
 ('你好','nǐ hǎo','xin chào','hello','cụm từ','你好！','Nǐ hǎo!','Xin chào!'),
 ('我','wǒ','tôi; mình','I; me','đại từ','我是学生。','Wǒ shì xuésheng.','Tôi là học sinh.'),
 ('你','nǐ','bạn','you','đại từ','你好。','Nǐ hǎo.','Xin chào bạn.'),
 ('他','tā','anh ấy; ông ấy','he; him','đại từ','他是老师。','Tā shì lǎoshī.','Anh ấy là giáo viên.'),
 ('她','tā','cô ấy; bà ấy','she; her','đại từ','她是学生。','Tā shì xuésheng.','Cô ấy là học sinh.'),
 ('是','shì','là','to be','động từ','我是中国人。','Wǒ shì Zhōngguó rén.','Tôi là người Trung Quốc.'),
 ('不','bù','không','not; no','phó từ','我不忙。','Wǒ bù máng.','Tôi không bận.'),
 ('有','yǒu','có','to have','động từ','我有书。','Wǒ yǒu shū.','Tôi có sách.'),
 ('在','zài','ở; tại','at; in','động từ/giới từ','我在家。','Wǒ zài jiā.','Tôi ở nhà.'),
 ('这','zhè','đây; này','this','đại từ','这是书。','Zhè shì shū.','Đây là sách.'),
 ('那','nà','kia; đó','that','đại từ','那是老师。','Nà shì lǎoshī.','Kia là giáo viên.'),
 ('哪','nǎ','nào','which','đại từ','你是哪国人？','Nǐ shì nǎ guó rén?','Bạn là người nước nào?'),
 ('谁','shéi','ai','who','đại từ','他是谁？','Tā shì shéi?','Anh ấy là ai?'),
 ('什么','shénme','cái gì; gì','what','đại từ','你叫什么名字？','Nǐ jiào shénme míngzi?','Bạn tên là gì?'),
 ('吗','ma','trợ từ nghi vấn','question particle','trợ từ','你好吗？','Nǐ hǎo ma?','Bạn khỏe không?'),
 ('好','hǎo','tốt; khỏe','good; well','tính từ','我很好。','Wǒ hěn hǎo.','Tôi rất khỏe.'),
 ('谢谢','xièxie','cảm ơn','thank you','động từ/cụm từ','谢谢你！','Xièxie nǐ!','Cảm ơn bạn!'),
 ('再见','zàijiàn','tạm biệt','goodbye','cụm từ','明天再见。','Míngtiān zàijiàn.','Ngày mai gặp lại.'),
 ('请','qǐng','mời; xin','please','động từ','请坐。','Qǐng zuò.','Mời ngồi.'),
 ('学生','xuésheng','học sinh; sinh viên','student','danh từ','我是学生。','Wǒ shì xuésheng.','Tôi là học sinh.'),
 ('老师','lǎoshī','giáo viên','teacher','danh từ','老师好！','Lǎoshī hǎo!','Em/chúng tôi chào thầy cô.'),
 ('中国','Zhōngguó','Trung Quốc','China','danh từ riêng','中国很大。','Zhōngguó hěn dà.','Trung Quốc rộng lớn.'),
 ('中文','Zhōngwén','tiếng Trung','Chinese language','danh từ','我学中文。','Wǒ xué Zhōngwén.','Tôi học tiếng Trung.'),
 ('人','rén','người','person','danh từ','三个人。','Sān ge rén.','Ba người.'),
 ('家','jiā','nhà; gia đình','home; family','danh từ','我回家。','Wǒ huí jiā.','Tôi về nhà.')
) as seed(hanzi,pinyin,meaning_vi,meaning_en,word_type,example_zh,example_pinyin,example_vi)
where cv.code='LH-HSK-2026-1'
and not exists (select 1 from public.vocabulary v
  where v.curriculum_version_id=cv.id and v.hsk_level=1 and v.hanzi=seed.hanzi);
