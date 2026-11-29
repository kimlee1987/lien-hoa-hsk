-- Final three entries to bring the Liên Hoa curated HSK 1 starter set to 150 records.
insert into public.vocabulary
 (curriculum_version_id,hsk_level,hanzi,pinyin,meaning_vi,meaning_en,word_type,example_zh,example_pinyin,example_vi,is_published)
select cv.id,1,s.hanzi,s.pinyin,s.meaning_vi,s.meaning_en,s.word_type,s.example_zh,s.example_pinyin,s.example_vi,true
from public.curriculum_versions cv
cross join (values
 ('东西','dōngxi','đồ vật; thứ','thing; object','danh từ','这是什么东西？','Zhè shì shénme dōngxi?','Đây là đồ gì?'),
 ('饭店','fàndiàn','nhà hàng','restaurant','danh từ','我们去饭店。','Wǒmen qù fàndiàn.','Chúng tôi đi nhà hàng.'),
 ('旁边','pángbiān','bên cạnh','beside','danh từ phương vị','学校旁边。','Xuéxiào pángbiān.','Bên cạnh trường.')
) as s(hanzi,pinyin,meaning_vi,meaning_en,word_type,example_zh,example_pinyin,example_vi)
where cv.code='LH-HSK-2026-1'
and not exists(select 1 from public.vocabulary v where v.curriculum_version_id=cv.id and v.hsk_level=1 and v.hanzi=s.hanzi);