insert into public.hanzi_radicals(radical,radical_name_vi,meaning_vi,stroke_count) values
('亻','Nhân đứng','người',2),('氵','Thủy ba chấm','nước',3),('口','Khẩu','miệng',3),('木','Mộc','cây',4),('女','Nữ','phụ nữ',3),('宀','Miên','mái nhà',3),('日','Nhật','mặt trời',4),('月','Nguyệt','mặt trăng',4),('扌','Thủ','tay',3),('忄','Tâm đứng','tim, cảm xúc',3),('讠','Ngôn','lời nói',2),('艹','Thảo','cỏ, thực vật',3)
on conflict (radical) do nothing;
insert into public.hanzi_character_catalog(character,pinyin,meaning_vi,stroke_count,radical,structure,components,data_source,data_license,data_version,reviewed) values
('你','nǐ','bạn',7,'亻','left_right','[{"character":"亻","meaning":"người","position":"left"},{"character":"尔","meaning":"thành phần chữ","position":"right"}]'::jsonb,'Liên Hoa HSK curated prototype','Liên Hoa HSK original content','prototype-1',false),
('好','hǎo','tốt; hay',6,'女','left_right','[{"character":"女","meaning":"nữ","position":"left"},{"character":"子","meaning":"con","position":"right"}]'::jsonb,'Liên Hoa HSK curated prototype','Liên Hoa HSK original content','prototype-1',false),
('明','míng','sáng; ngày mai',8,'日','left_right','[{"character":"日","meaning":"mặt trời","position":"left"},{"character":"月","meaning":"mặt trăng","position":"right"}]'::jsonb,'Liên Hoa HSK curated prototype','Liên Hoa HSK original content','prototype-1',false),
('休','xiū','nghỉ',6,'亻','left_right','[{"character":"亻","meaning":"người","position":"left"},{"character":"木","meaning":"cây","position":"right"}]'::jsonb,'Liên Hoa HSK curated prototype','Liên Hoa HSK original content','prototype-1',false),
('林','lín','rừng; nhiều cây',8,'木','left_right','[{"character":"木","meaning":"cây","position":"left"},{"character":"木","meaning":"cây","position":"right"}]'::jsonb,'Liên Hoa HSK curated prototype','Liên Hoa HSK original content','prototype-1',false),
('家','jiā','nhà; gia đình',10,'宀','top_bottom','[{"character":"宀","meaning":"mái nhà","position":"top"},{"character":"豕","meaning":"thành phần dưới","position":"bottom"}]'::jsonb,'Liên Hoa HSK curated prototype','Liên Hoa HSK original content','prototype-1',false)
on conflict (character) do nothing;
insert into public.hanzi_vocabulary_character_map(vocabulary_id,character,character_position)
select v.id, split_char.character, split_char.position::smallint
from public.vocabulary v
cross join lateral regexp_split_to_table(v.hanzi,'') with ordinality as split_char(character,position)
join public.hanzi_character_catalog c on c.character=split_char.character
where v.is_published=true
on conflict do nothing;