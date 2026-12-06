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

-- Task 02
select Departments.Code as DepartmentCode,
       Departments.Name as DepartmentName,
       Courses.Code as CourseCode,
       coalesce(Courses.Title, N'No Courses Available') as CourseTitle
from [academic].[Departments] as Departments
left join [academic].[Courses] as Courses
on Courses.DepartmentId = Departments.Id
order by Departments.Name ASC, Courses.Title ASC;

-- Task 03
select StudentProfiles.StudentNumber,
       concat(Users.FirstName,' ', Users.LastName) as FullName,
       Users.Email,
       coalesce(Users.PhoneNumber, N'Not Provided'),
       StudentProfiles.AdmissionDate as Admitted,
       datediff(day, AdmissionDate, getutcdate()) as DaysSinceAdmission,
       StudentProfiles.CurrentGpa
from [identity].[StudentProfiles] as StudentProfiles
left join [identity].[Users] as Users
on Users.Id = StudentProfiles.UserId
order by StudentProfiles.AdmissionDate DESC, StudentProfiles.StudentNumber ASC;

-- Task 04
select Courses.Code as Code,
       Courses.Title as Course,
       Courses.CreditHours as CreditHours,
       Courses.Price as Price
from [academic].[Courses] as Courses
left join [content].[CourseModules] as Modules
    on Modules.CourseId = Courses.Id
where Courses.IsActive = 1
  and Modules.CourseId is null
order by Courses.CreditHours DESC, Courses.Title ASC;

-- Task 05
select StudentProfiles.StudentNumber as StudentNo,
       Invoices.InvoiceNumber as Invoice,
       Invoices.TotalAmount as Total,
       Invoices.PaidAmount as Paid,
       (TotalAmount - PaidAmount) as Remaining,
       convert(char(16), Invoices.DueAtUtc, 120) as DueUTC,
       datediff(day, DueAtUtc, GETUTCDATE()) as DaysUntilDue
from [identity].[StudentProfiles] as StudentProfiles
inner join [finance].[Invoices] as Invoices
    on Invoices.StudentId = StudentProfiles.Id
where TotalAmount > PaidAmount
order by Remaining DESC, Invoice ASC

-- Task 06
select Invoices.InvoiceNumber as Invoice,
       Invoices.TotalAmount as InvoiceTotal,
       coalesce(Payments.Amount, 0.00) as Payment,
       convert(char(16), Payments.PaidAtUtc, 120) as PaidAtUtc,
       (case 
       when Payments.Id is null then N'No Qualifying Payment'
       else  N'Payment Recorded'
       end) as Status
from [finance].[Invoices] as Invoices
left join [finance].[Payments] as Payments
    on Payments.InvoiceId = Invoices.Id
    and Payments.Amount >= 500
order by Invoice ASC, PaidAtUtc DESC

-- Task 07
select
        Courses.Title as Course,
        concat(Courses.Code,'-',Sections.SectionCode) as Section,
        Terms.Name as Term,
        Sections.Capacity as Seats,
        datediff(day, Terms.StartDate, Terms.EndDate) as TermLengthDays
from [academic].[Courses] as Courses
inner join [delivery].[Sections] as Sections
on Sections.CourseId = Courses.Id
inner join [delivery].[AcademicTerms] as Terms
on Terms.Id = Sections.TermId
where Courses.IsActive = 1
order by Terms.StartDate DESC, Section ASC

-- Task 08
select
        StudentProfiles.StudentNumber as StudentNo,
        concat(Users.FirstName, ' ', Users.LastName) as FullName,
        Sections.SectionCode as Section,
        convert(char(16), Enrollments.EnrolledAtUtc, 120) as EnrolledAtUtc,
        Enrollments.FinalScore as FinalScore,
        coalesce(Enrollments.FinalGrade, N'Pending') as Grade
from [identity].[StudentProfiles] as StudentProfiles
inner join [identity].[Users] as Users
on Users.Id = StudentProfiles.UserId
left join [delivery].[Enrollments] as Enrollments
on Enrollments.StudentId = StudentProfiles.Id
inner join [delivery].[Sections] as Sections
on Sections.Id = Enrollments.SectionId
order by Enrollments.FinalScore DESC, StudentProfiles.StudentNumber ASC;

-- Task 09
select
        Courses.Title as Course,
        Modules.Title as Module,
        Lessons.Title as Lesson,
        coalesce(Lessons.EstimatedMinutes, 0) as Minutes,
        (
        case
        when Lessons.IsPublished = 1 then N'Ready'
        when Lessons.IsPublished = 0 then N'Draft'
        when Modules.Title is null then N'Module Missing'
        when Lessons.Title is null then N'Lesson Missing'
        end
        ) as Status
from [academic].[Courses] as Courses
left join [content].[CourseModules] as Modules
on Modules.CourseId = Courses.Id
left join [content].[Lessons] as Lessons
on Lessons.ModuleId = Modules.Id
order by Courses.Title ASC, Modules.SortOrder ASC, Lessons.SortOrder ASC

-- Task 10
select
        Instructor.EmployeeNumber as EmployeeNo,
        Concat(Users.FirstName, ' ', Users.LastName) as Instructor,
        Instructor.AcademicTitle as Title,
        Courses.Title as Course,
        Sections.SectionCode as Section,
        datediff(month, Instructor.HireDate, GETUTCDATE()) as MonthsOfService,
        (case
            when SectionInstructors.IsPrimary = 1 then N'Lead Instructor'
            when SectionInstructors.IsPrimary = 0 then N'Supporting Instructor'
        end) as Responsibility
from [identity].[InstructorProfiles] as Instructor
inner join [identity].[Users] as Users
on Users.Id = Instructor.UserId
left join [delivery].[SectionInstructors] as SectionInstructors
on SectionInstructors.InstructorId = Instructor.Id
left join [delivery].[Sections] as Sections
on Sections.Id = SectionInstructors.SectionId
left join [academic].[Courses] as Courses
on Courses.Id = Sections.CourseId
order by Instructor.HireDate ASC, Instructor ASC

-- Task 11
select
        Student.StudentNumber as StudentNo,
        concat(Users.FirstName, ' ', Users.LastName),
        Courses.Code as Code,
        Courses.Title as Course,
        Sections.SectionCode as Section,
        Courses.PassingScore as PassMark,
        Enrollments.FinalScore as Score,
        (Enrollments.FinalScore - Courses.PassingScore) as Difference,
        (
        case
        when Enrollments.FinalScore >= Courses.PassingScore then N'Passed'
        when Enrollments.FinalScore < Courses.PassingScore then N'Failed'
        else N'Pending'
        end
        ) as Result
from [identity].[StudentProfiles] as Student
inner join [identity].[Users] as Users
on Users.Id = Student.UserId
inner join [delivery].[Enrollments] as Enrollments
on Enrollments.StudentId = Student.Id
inner join [delivery].[Sections] as Sections
on Sections.Id = Enrollments.SectionId
inner join [academic].[Courses] as Courses
on Courses.Id  = Sections.CourseId
order by Course ASC, Score DESC 

-- Task 12
select Courses.Title as Course,
       Sections.SectionCode as Section,
       Sections.Capacity as Capacity,
       count(distinct Enrollments.StudentId) as SeatsTaken,
       Sections.Capacity - count(distinct Enrollments.StudentId) as SeatsLeft,
       cast(
           100.0 * count(distinct Enrollments.StudentId) / nullif(Sections.Capacity, 0)
           as decimal(10, 2)
       ) as OccupancyPercent
from [delivery].[Sections] as Sections
inner join [academic].[Courses] as Courses
    on Courses.Id = Sections.CourseId
inner join [delivery].[Enrollments] as Enrollments
    on Enrollments.SectionId = Sections.Id
inner join [ref].[EnrollmentStatuses] as EnrollmentStatuses
    on EnrollmentStatuses.Id = Enrollments.EnrollmentStatusId
where Courses.IsActive = 1
  and EnrollmentStatuses.CountsTowardCapacity = 1
group by Sections.Id, Courses.Title, Sections.SectionCode, Sections.Capacity
having count(distinct Enrollments.StudentId) >= 20
order by OccupancyPercent desc, Section asc;

-- Task 13
select Courses.Code as Code,
       Courses.Title as Course,
       count(*) as Graded,
       max(Enrollments.FinalScore) as Highest,
       min(Enrollments.FinalScore) as Lowest,
       cast(avg(Enrollments.FinalScore) as decimal(5, 2)) as Average,
       sum(case when Enrollments.FinalScore >= Courses.PassingScore then 1 else 0 end) as Passed,
       sum(case when Enrollments.FinalScore < Courses.PassingScore then 1 else 0 end) as Failed
from [academic].[Courses] as Courses
inner join [delivery].[Sections] as Sections
    on Sections.CourseId = Courses.Id
inner join [delivery].[Enrollments] as Enrollments
    on Enrollments.SectionId = Sections.Id
where Courses.IsActive = 1
  and Enrollments.FinalScore is not null
group by Courses.Id, Courses.Code, Courses.Title
having count(*) >= 10
   and avg(Enrollments.FinalScore) >= 85
order by Average desc, Code asc;

-- Task 14
select year(Enrollments.EnrolledAtUtc) as Year,
       month(Enrollments.EnrolledAtUtc) as MonthNo,
       format(min(Enrollments.EnrolledAtUtc), 'MMMM', 'en-US') as Month,
       count(*) as Enrollments,
       count(distinct Enrollments.StudentId) as Students,
       count(distinct Sections.CourseId) as Courses
from [delivery].[Enrollments] as Enrollments
inner join [delivery].[Sections] as Sections
    on Sections.Id = Enrollments.SectionId
where Enrollments.EnrolledAtUtc >= datefromparts(year(getutcdate()), 1, 1)
  and Enrollments.EnrolledAtUtc < datefromparts(year(getutcdate()) + 1, 1, 1)
group by year(Enrollments.EnrolledAtUtc),
         month(Enrollments.EnrolledAtUtc)
having count(*) >= 20
order by Year asc, MonthNo asc;

-- Task 15
select Courses.Code as Code,
       Courses.Title as Course,
       Courses.Price as Price
from [academic].[Courses] as Courses
where Courses.IsActive = 1
  and Courses.Price > (
      select avg(OpenCourses.Price)
      from [academic].[Courses] as OpenCourses
      where OpenCourses.IsActive = 1
  )
order by Courses.Price desc, Courses.Code asc;

-- Task 16
select Courses.Code as Code,
       Courses.Title as Course,
       Courses.CreditHours as CreditHours,
       Courses.Price as Price
from [academic].[Courses] as Courses
where Courses.IsActive = 1
  and Courses.CreditHours in (
      select distinct top (2) OpenCourses.CreditHours
      from [academic].[Courses] as OpenCourses
      where OpenCourses.IsActive = 1
      order by OpenCourses.CreditHours desc
  )
order by Courses.CreditHours desc,
         Courses.Price desc,
         Courses.Code asc;

-- Task 17
select Courses.Code as Code,
       Courses.Title as Course,
       Courses.CreditHours as CreditHours,
       Courses.Price as Price
from [academic].[Courses] as Courses
where Courses.IsActive = 1
  and Courses.Price = (
      select max(LowerPricedCourses.Price)
      from [academic].[Courses] as LowerPricedCourses
      where LowerPricedCourses.IsActive = 1
        and LowerPricedCourses.Price < (
            select max(OpenCourses.Price)
            from [academic].[Courses] as OpenCourses
            where OpenCourses.IsActive = 1
        )
  )
order by Courses.CreditHours desc,
         Courses.Title asc,
         Courses.Code asc;

-- Task 18
select upper(Departments.Name) as Department,
       Courses.Code as Code,
       Courses.Title as Course,
       Courses.Price as Price
from [academic].[Courses] as Courses
inner join [academic].[Departments] as Departments
    on Departments.Id = Courses.DepartmentId
where Courses.IsActive = 1
  and Courses.Price = (
      select max(DepartmentCourses.Price)
      from [academic].[Courses] as DepartmentCourses
      where DepartmentCourses.DepartmentId = Courses.DepartmentId
        and DepartmentCourses.IsActive = 1
  )
order by Department asc, Course asc, Code asc;

-- Task 19
select Departments.Name as Department,
       count(*) as GradedCourses,
       cast(avg(CourseAverages.CourseAverage) as decimal(5, 2)) as DepartmentAverage
from (
    select Courses.DepartmentId,
           avg(Enrollments.FinalScore) as CourseAverage
    from [academic].[Courses] as Courses
    inner join [delivery].[Sections] as Sections
        on Sections.CourseId = Courses.Id
    inner join [delivery].[Enrollments] as Enrollments
        on Enrollments.SectionId = Sections.Id
    where Enrollments.FinalScore is not null
    group by Courses.Id, Courses.DepartmentId
) as CourseAverages
inner join [academic].[Departments] as Departments
    on Departments.Id = CourseAverages.DepartmentId
group by Departments.Id, Departments.Name
order by DepartmentAverage desc, Department asc;

-- Task 20
set statistics io on;
set statistics time on;

-- Developer A
select distinct
       s.Id,
       s.StudentNumber
from [identity].StudentProfiles as s
inner join delivery.Enrollments as e
    on e.StudentId = s.Id
order by s.StudentNumber, s.Id;

-- Developer B
select
       s.Id,
       s.StudentNumber
from [identity].StudentProfiles as s
where exists (
    select 1
    from delivery.Enrollments as e
    where e.StudentId = s.Id
)
order by s.StudentNumber, s.Id;

set statistics io off;
set statistics time off;
