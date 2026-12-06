-- Task 01
select Courses.Code,
       upper(Courses.Title),
       Departments.Name,
       Courses.CreditHours,
       Courses.Price
from [academic].[Courses] as Courses
inner join [academic].[Departments] as Departments
on Departments.Id = Courses.DepartmentId
where Courses.IsActive = 1
order by Courses.Price DESC, Courses.Code ASC;

