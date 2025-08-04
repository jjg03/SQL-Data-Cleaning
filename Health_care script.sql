
-- Check for duplicate

with cte_dup as
	(
	select *, row_number() over (partition by 	`name`,`age`,`gender`,`blood type`,`medical condition`,`date of admission`,
											`doctor`,`hospital`,`insurance provider`,`billing amount`, `room number`,
											`admission type`,`discharge date`,`medication`,`test results`) as row_num										
	from healthcare_dataset
	)
select * from cte_dup
where row_num > 1;

alter table healthcare
add column row_dup int;

select * from healthcare;


-- remove row_dup from healthcare

alter table healthcare
drop column row_dup;

insert into healthcare
	select *, row_number() over (partition by 	`name`,`age`,`gender`,`blood type`,`medical condition`,`date of admission`,
											`doctor`,`hospital`,`insurance provider`,`billing amount`, `room number`,
											`admission type`,`discharge date`,`medication`,`test results`) as row_dup
	from healthcare_dataset;		

delete from healthcare
where row_dup > 1;

-- duplicates deleted on the new table 'healthcare', 534 affected
-- check all values in the columns to standardize

select distinct(`Name`) from healthcare; -- will fix capitalization, remove prefix and split names to first, last, and suffix
select distinct(`age`) from healthcare; -- age is good. no fix
select distinct(`gender`) from healthcare; -- female and male. no fix
select distinct(`Blood type`) from healthcare; -- no trailings or duplicates. no fix
select distinct(`Medical Condition`) from healthcare; -- no trailings or duplicates. no fix
select distinct(`Date of admission`) from healthcare; -- in text form will change to date
select distinct(`doctor`) from healthcare; -- good capitalization. will only remove prefix and split names to first, last, and suffix
select distinct(`hospital`) from healthcare; -- dont know if the names are correct. no fix
select distinct(`Insurance provider`) from healthcare; -- no trailings or duplicates. no fix
select distinct(`Billing amount`) from healthcare; -- will round to 2 decimal position
select distinct(`room number`) from healthcare; -- no fix
select distinct(`admission type`) from healthcare; -- no trialings or duplicates. no fix
select distinct(`Discharge date`) from healthcare; -- in text form will change to date
select distinct(`Medication`) from healthcare; -- no trailings or duplicates. no fix
select distinct(`Test results`) from healthcare; -- no trailings or duplicates. no fix

update healthcare
set `name` = lower(`name`);

select distinct(substring_index(`name`,' ',1))
from healthcare
where `name` like '%. %' or
`name` like 'miss%';

-- dr.
-- mr.
-- mrs.
-- ms. -- there could be miss?

select `name`, trim(
					replace(
                    replace(
                    replace(
                    replace(
                    replace(
							`name`, 'dr.', '')
                            ,'mr.', '')
                            ,'mrs.','')
							,'ms.','')
                            ,'miss','')
                            ) as name_nopref
from healthcare
where `name` like '%. %' or
`name` like 'miss%';

-- changed `name` to no prefix

update healthcare
set `name` = trim(
					replace(
                    replace(
                    replace(
                    replace(
                    replace(
							`name`, 'dr.', '')
                            ,'mr.', '')
                            ,'mrs.','')
							,'ms.','')
                            ,'miss','')
                            );

-- count spaces to determine how many words per name

select `name`, length(`name`)-length(replace(`name`,' ', '')) as space_count
from healthcare
order by length(`name`)-length(replace(`name`,' ', '')) desc;

-- longest is 3 words. check the last word of 3 worded names to see if last name or suffix. 

select distinct(substring_index(`name`, ' ', -1))
from healthcare
where length(`name`)-length(replace(`name`,' ', '')) > 1;

-- all are suffixes. We'll create a new column for suffixes. 
-- md
-- jr.
-- phd
-- ii
-- dds
-- dvm
-- iv
-- iii
-- v

select `name`, substring_index(`name`, ' ', -1)
from healthcare
where length(`name`)-length(replace(`name`,' ', '')) > 1;

alter table healthcare
add column `name suffix` text;

update healthcare
set `name suffix` = case
	when length(`name`)-length(replace(`name`,' ', '')) > 1 then substring_index(`name`, ' ', -1)
    else null
    end;

-- new column created for suffixes. 

-- create new column for first name and last name

alter table healthcare
add column `first name` text,
add column `last name` text
;

select * from healthcare;

select `name`, substring_index(`name`,' ',1), substring_index(substring_index(`name`,' ',2),' ', -1)
from healthcare;

update healthcare
set `first name` = substring_index(`name`,' ',1),
	`last name` = substring_index(substring_index(`name`,' ',2),' ', -1);

-- columns created

-- proper capitalization for suffixes, first name, last name

select `first name`, `last name`, `name suffix`, 
		Concat(Upper(left(`first name`,1)), substring(`first name`,2)) as First_name,
        Concat(Upper(left(`last name`,1)), substring(`last name`,2)) as Last_name,
        Case
			When `name suffix` = 'jr.' then 'Jr.'
            When `name suffix` = 'phd' then 'PhD'
            Else Upper(`name suffix`)
		end as Name_suffix
from healthcare
where `name suffix` is not null;

update healthcare
set `first name` = Concat(Upper(left(`first name`,1)), substring(`first name`,2)),
	`last name` = Concat(Upper(left(`last name`,1)), substring(`last name`,2)),
    `name suffix` = case
			When `name suffix` = 'jr.' then 'Jr.'
            When `name suffix` = 'phd' then 'PhD'
            Else Upper(`name suffix`)
            end;
          
-- done with capitalization
-- set full name to last name, first name, suffix format

alter table healthcare
rename column `name` to `full name`;

select `full name`, 
	Case
		When `name suffix` is not null then concat(`last name`,', ',`first name`,', ',`name suffix`)
		else concat(`last name`,', ',`first name`)
        end as full_name
from healthcare;

update healthcare
set `full name` = case
	When `name suffix` is not null then concat(`last name`,', ',`first name`,', ',`name suffix`)
		else concat(`last name`,', ',`first name`)
        end;
        
-- next is to do it again but for doctor

-- check max number of words in doctor name

select doctor, (length(doctor) - length(replace(doctor, ' ', '')))
from healthcare
order by (length(doctor) - length(replace(doctor, ' ', ''))) desc;

-- same with patients names, lets remove prefixes. and create columns for first, last, suffix

select doctor, trim(
					replace(
                    replace(
                    replace(
                    replace(
                    replace(
							`doctor`, 'Dr.', '')
                            ,'Mr.', '')
                            ,'Mrs.','')
							,'Ms.','')
                            ,'Miss','')
                            ) as name_nopref
from healthcare;

update healthcare
set doctor = trim(
					replace(
                    replace(
                    replace(
                    replace(
                    replace(
							`doctor`, 'Dr.', '')
                            ,'Mr.', '')
                            ,'Mrs.','')
							,'Ms.','')
                            ,'Miss','')
                            )
	where `doctor` like '%. %' or
`doctor` like 'miss%';


select doctor, (length(doctor) - length(replace(doctor, ' ', '')))
from healthcare
order by (length(doctor) - length(replace(doctor, ' ', ''))) desc;

select distinct(substring_index(doctor, ' ' , -1))
from healthcare
where (length(doctor) - length(replace(doctor, ' ', ''))) > 1;

alter table healthcare
add column doctor_first text,
add column doctor_last text,
add column doctor_suffix text;

update healthcare
set doctor_suffix = case
		when (length(doctor) - length(replace(doctor, ' ', ''))) > 1 then substring_index(doctor, ' ' , -1)
        else null
        end;
        
update healthcare
set doctor_first = substring_index(doctor,' ',1),
	doctor_last = substring_index(substring_index(doctor,' ', 2),' ', -1);

select doctor, doctor_first, doctor_last, doctor_suffix
from healthcare;

alter table healthcare
rename column doctor to doctor_name;

update healthcare
set doctor_name = case
	when doctor_suffix is not null then concat(doctor_last,', ', doctor_first, ', ',doctor_suffix)
	else concat(doctor_last,', ', doctor_first)
    end;
    
Select doctor_name, doctor_first, doctor_last, doctor_suffix
from healthcare;

-- doctor done

-- next billing amount to 2 decimal places rounded. stays as 'double' type

select `billing amount`, round(`billing amount`, 2)
from healthcare;

update healthcare
set `billing amount` = round(`billing amount`, 2);

alter table healthcare
modify column `date of admission` date,
modify column `discharge date` date;

-- Done with standardization. will change column names and order in navigator. below will be the code generated


ALTER TABLE `healthcare_data`.`healthcare` 
CHANGE COLUMN `first name` `First Name` TEXT NULL DEFAULT NULL AFTER `Full Name`,
CHANGE COLUMN `last name` `Last Name` TEXT NULL DEFAULT NULL AFTER `First Name`,
CHANGE COLUMN `name suffix` `Name Suffix` TEXT NULL DEFAULT NULL AFTER `Last Name`,
CHANGE COLUMN `doctor_first` `Doctor First Name` TEXT NULL DEFAULT NULL AFTER `Doctor Name`,
CHANGE COLUMN `doctor_last` `Doctor Last Name` TEXT NULL DEFAULT NULL AFTER `Doctor First Name`,
CHANGE COLUMN `doctor_suffix` `Doctor Suffix` TEXT NULL DEFAULT NULL AFTER `Doctor Last Name`,
CHANGE COLUMN `full name` `Full Name` TEXT NULL DEFAULT NULL ,
CHANGE COLUMN `date of admission` `Date of Admission` DATE NULL DEFAULT NULL ,
CHANGE COLUMN `doctor_name` `Doctor Name` TEXT NULL DEFAULT NULL ;

-- Done will import data to excel to further work on
