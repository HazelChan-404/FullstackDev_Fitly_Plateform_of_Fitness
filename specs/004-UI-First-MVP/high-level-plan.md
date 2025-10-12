High Level overview of this app
- including both diet and workout tracking
- Develop the UI first, functionality second, backend data provider and database last
- A fitness and diet tracker for user's workout sessions across different exercises on their mobile device, and their daily meal. 
- The app targets to be available on both iOS and Android platforms and web
- 


Development Process:
- Break this high level down in stages, complete the high level UI and navigation first, then build the functionalities within each tab


Technology Stack and Architecture:
- Local only: all data will be saved locally, no cloud support or uploading data to cloud, 
- Use Flutter to develop this app
- Flutter navigation and State Management: strong state management with Riverpod; 
- App local database: local database support via Drift (SQLite); 


App Tabs
- Main Tab: Main metrics for both Daily Diet macros and Exercise, showing how many calorie the user has left for that daily to archive their goal. Use good colouring to distinguish remaining quota vs what is already over
	- 
- Diet Tab:
	- Log Food Button: on the top, has a big button to "Log Food"
	- Daily Diet Target Bar: a thin horizontal bar showing how much calorie already consumed for that day with the daily calorie goal, plus if any calorie with tiny labels on top of the color bar showing the values
	- Daily Consumed Nutrition Consumed Panel: showing a breakdown of all the different types of nutrition the user already consumed, quota remaining and the daily goal for that type of nutrition; Ensure use appropriate unit for each type of nutrition. For each value, show both the actual value and the percentage. If the consumed value is greater than the goal, show the extra portion as red.
- Plus button: as a short cut to data entry; user click on this, this pop up few smaller circle icon to quick data entry: add food, snack, starting a workout, weight, 
- Workout Tab:
	- Start Workout Button: on the top, has a big button to "Start New Workout"
	- Routine Template Panel: a panel to show a list of routine the user set and enable user to click and start a new workout with that routine, for example: Chest day, Leg day, Back day, etc
	- Workout History Calendar: a panel to show a calendar with a star on the dates which users did at least 1 workout
	- Workout History Panel: a panel to show the quick overview of past workout order by recent dates, showing relevent information:
		- for workout: show the date, volume [lbs], a list of exercises done with workout duration, exercise name, sets, weights, est calorie burned, 
- Setting Tab:
	- Private Profile Panel: enable user to set Name, profile picture, Gender, Birthday, Current Weight, Target Weight, 
	- Feedback: enable user to send feedback; this pop out a panel for feedback submission, 