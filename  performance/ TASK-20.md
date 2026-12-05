"Which one is faster, and will it always be?" Answer with measurements, not
opinions.?

مكنش في اي اختلاف بين الاتنين لما شغلت ال actual plan or SET STATISTICS IO ON; and SET STATISTICS
TIME ON; نفس الخطة بالظبط ف تقريبا نغس السرعة والوقت الماخوذ 

لكن لا مش دايما النتسجة كده ممكن تتغير طبعا لعده اسباب منها زيادة البيانات ممكن يغير لخطة او لو عملت index مثلا 



--20.1
 -- two develober a & b returns 41 rows 

 SELECT DISTINCT s.Id, s.StudentNumber
 FROM [identity].StudentProfiles AS s
 INNER JOIN delivery.Enrollments AS e ON e.StudentId = s.Id
EXCEPT
SELECT s.Id, s.StudentNumber
 FROM [identity].StudentProfiles AS s
 WHERE EXISTS (SELECT 1 FROM delivery.Enrollments AS e WHERE e.StudentId = s.Id);
 -- there is no result here so there are have the same number of rows


SELECT s.Id, s.StudentNumber
 FROM [identity].StudentProfiles AS s
 WHERE EXISTS (SELECT 1 FROM delivery.Enrollments AS e WHERE e.StudentId = s.Id)
EXCEPT
SELECT DISTINCT s.Id, s.StudentNumber
 FROM [identity].StudentProfiles AS s
 INNER JOIN delivery.Enrollments AS e ON e.StudentId = s.Id;
  -- there is no result here so there are have the same number of rows


 --20.3
 -- what it does and why SQL Server chose it.?
 -- بيمر علي كل الصفوف في الجداول عشان يجيب المطلوب nonclustered index
 -- stream aggregate بيشيل التكرار علي البيانات المترتبة اختاره لانه سريع ومش محتاج ذاكرة لما تكةن البيانات مترتبة 
 -- parallisim يعيد توزيع الصفوف علي ال threads اختارة عشان يوزع الحمل البيانات علي اكتر من نواه 
 -- hash match بيشيل التكرار في البيانات لكنه بياخد من الذاكرة عشان يعمل hash function لتؤتيبهم 
 --Bitmap بيعمل فلتر يصف القيم اللي شبه بعض لتقليل الصفوف غير الضرورية بعدين 
 -- hash match inner join بيعمل الربط بيت الجدولين اختارة لانه مناسب لحجم البيانات اللي في كل جدول اللي محتاجها وهو اوفر تكلفة في الحالة دي البيانات كبيرة نسبيا 
 -- paralisim بيجمع المخرجات اللي في ال threads اختارة لاعاده تجميع النتيجة النهائية 

  --logical from physical operators??
  -- scan قراءة البيانات كلها كل الصفوف 
  --agregate بيشيل هنا التكرار في البيانات 
  --distrubute stream بيوزع الصفوف عبرال thresds 
  -- Bitmap بيصفي البيانات باستخدام خريطة 
  -- inner join بيربطلي بين جدولين 
  -- sort بيرتبلي البيانات حسب المطلوب 
  -- gather stream بيجمعلي البيانات في الاخر النتيجة 


  --20.4
  -- Explain how each query gets rid of students with many enrollments. Where in the plan does it happen؟؟
  -- in developer a بيشيل التكرار باستخدام select distincit  -> iner join ,, in excution plan in stream aggreagate and hash match 
  -- in developer b بيشيل لتكرار باستخدام were exisit -> semi join ,, in excution plan in stream aggreagate and hash match 

  --20.5
  -- Say whether you see an Index Seek, Index Scan, Table Scan, Sort or Aggregate, and on which table??
  -- there is only index scan on studentsprofiles table and there is sort للترتيب and aggregate لازالة التكرار في البيانات 

  --20.6
  -- Compare logical and physical reads from STATISTICS IO, and CPU and elapsed time from STATISTICS TIME??
  --logical reads for A & B : 2.343 
  --physical read for a & b : 0
  -- CPU for a : 1.516 , for b : 1.546  -> all in the memory (cash)
  -- elapsed for a : 1.736 , for b : 1.985
  -- متقاربين وفرق بسيط جدا بينهم 

  --20.7
 --  Warm up both queries. Then run each one 5 times under the same conditions, alternating which runs first.

 -- elapsed for a : 1985, 1812, 1817, 1777, 1899
 -- elapsed for b : 1828, 1815, 1788, 1887, 1825

--Average the elapsed time
-- for developer a : 1858ms
--for developer b : 1828.6ms


--20.8
 --Decide which query is faster and explain why. Then explain whether that answer could flip if the data grows or the indexes change??
 -- query B is faster لكن بفارق بسيط جدا لان ال where exisit بتوقف اول ما تلاقي النتيجية اللي هي عيزاها علي طول مش بتكمل تدير في معلومتت هي خلاص مش محتاجاها -> semi join 
 -- لكن ال inner join بتفضل تدور تكمل في كل المعلومات في البيانات 
 -- لكن اذا زادت المعلومات بشكل كبير مثلا ممكن يغير ال excution plan ف مش شرط ابدا يفضل هو الاسرع دايما او لو مكفتش الميموري كمان 
 -- وممكن طبعا مع تغيير ال index ف يقرر مثلا يغيره مع زياده البيانات 