-- add menu
	--Procurement
		--Center List
		--Farmer List
--		_____________________
		--Daily Collection
		
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (208, 2, $$Procurement$$, null, false, 4.9, null, null, null, null);
	
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (209, 208, $$Proc Center Master$$, null, false, 1, null, null, null, null);
	
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (210, 208, $$Proc Member Master$$, null, false, 2, null, null, null, null);
	
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (213, 208, $$Milk Rate Chart$$, null, false, 2.1, null, null, true, null);
	
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (211, 208, $$Proc Entry$$, null, false, 3, null, null, null, null);
	
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (214, 208, $$Proc Payment$$, null, false, 4, null, null, true, null);
	
INSERT INTO public.menu_master(
	menu_id, menu_group, menu_name, menu_shortcut, menu_visibility, menu_position, icon_location, dialog_name, add_seperator, grid_id)
	VALUES (215, 208, $$Proc Bank Payment$$, null, false, 5, null, null, true, null);
	
	
--add dropdown 5072
--add grid 781	
--add grid 782
--add grid 790
--add grid 791
--add grid 792

--insert table column 583
--insert printing group 7
		

--grids 784, 783
