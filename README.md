Report goes here. If you do not know how to write in Markdown check out: https://www.markdownguide.org/basic-syntax/  (Delete before deadline)

# Meal Magnet - A conversational Agent
<br>

#### Group: T5
#### Kartik Patil, 2754540, k.patil@student.vu.nl
#### Aleksandra Anna Zdanowicz, 2800473, a.a.zdanowicz@student.vu.nl
#### Alexandru Matias Nita, 2798759, a.m.nita@student.vu.nl
#### Roni Oszkár Szabó, 2799679, r.o.szabo@student.vu.nl
#### Temel Kevin Gur, 2762701, t.k.guer@student.vu.nl
#### Daniel Schlitt Ujvary, 2823958, d.schlitt.ujvay@student.vu.nl

## Table of contents
1. Introduction
2. Functionality of the Agent
3. Intent and Slot classifier
4. Exclusion
5. Extentension to the pipeline
6. Pilot user study
7. Conclusion
8. Appendix

## 1. Introduction

### 1.1 Project Overview
The Meal Magnet project focuses on developing a Task-Oriented Spoken Dialogue System (TOSDS) designed to recommend recipes from a database of nearly 1,000 options. These systems are designed to handle structured tasks through conversation and are therefore particularly fitting for an interactive recipe recommendation. Quite logically, the agent's primary way of interaction is speech, complemented by a visual interface showing relevant information. Users can specify preferences and constraints such as ingredients, cooking time, and dish type, and the agent processess these inputs effectively to provide accurate recommendations.

A key challenge is handling the variability in how users express their needs while reasoning over a large recipe knowledge base. The project begins with a Prolog database and a basic agent template, focusing on building conversational capabilities, systematic testing of the system, and refinement of its performance. Additionally, creative enhancements are made to make the system more functional and result in a fully operational system that guides users in finding and selecting recipes easily.

### 1.2 Goals
Our key objective of this project was to simplify the process of choosing recipes by developing a conversational agent that understands user preferences and constraints in order to make relevant recipe suggestions in an easy and interactive manner. This would help to improve user convenience, making the task of discovering new recipes more time-efficient, personalized, and engaging.

## 2. Functionality of the Agent

### Functionality
The primary function of the agent is to manage a dialog between the user and the agent. MARBEL provides an dialog engine to handle conversational patterns, agent responses and much more, to effectively engage the user in a captivating conversation. This is done by creating specific patterns which are to be expected in conversation, for example a greeting. As this agent is expected to find out what kind of recipes the user might like to prepare, we were able to determine conversation patterns according to research done by Robert J. Moore and Raphael Arar in their book “Conversational UX Design: A Practitioner’s Guide to the Natural”. For example, a greeting according to Moore and Arar can be expected to go as following: Agent: “Hello”,  User: “Hi”, where the agent starts by saying a greeting and user does the same back. According to Moore and Arar’s taxonomy, this pattern is classified as C1.0, and is simplified to c10 in MARBEL’s dialog engine for simplicity’s sake. Many other such patterns were defined using Moore and Arar’s taxonomy to help guide a conversation between the agent and the user.

Another function of MARBEL is its connection Google Dialogflow, which serves as the Automatic Speech Recogniser (ASR) as well a Natural Language Processor (NLP). Dialogflow was trained by us to recognize a large array of intents the user might have in mind when it comes to selecting a recipe, such as wanting to add a requirement. When this happens, Dialogflow correctly recognizes the user’s intents and also breaks down the user’s sentence to extract to which exact entity each word might belong. For example, when a user asks for a recipe with eggs, Dialogflow will send MARBEL 2 bits of information, first the intent addFilter, and that “eggs” belong to the ingredient feature category. Dialogflow works together with MARBEL to help the user tailor their recipe selection according to their requirements.

In order to select a recipe according the user’s wishes, the agent uses Prolog to help with knowledge representation and reasoning. The aforementioned intents and features received from Dialogflow are processed using facts and predicates created in Prolog to help the agent decide its course of action. For example, if the user says something where Dialogflow recognizes an addFilter intent, and also what feature the user wants to add, for example an ingredient, this prolog rule

`
applyFilter('ingredient', Ingredient, RecipeIDsIn, RecipeIDsOut) :-
	findall(RecipeID, (member(RecipeID, RecipeIDsIn), hasIngredient(RecipeID, Ingredient)), RecipeIDsOut).
`

filters out all recipes that do not match the user’s request. Another example would be the user asking for a random recommendation:

`
pattern([a50recipeSelect, [agent, specifyGoal], [user, requestRecommendation], [agent, recommend]...`

`text(recommend, Txt) :- currentRecipe(ID), recipeName(ID, Name), string_concat("What about ", Name, Txt).`


where multiple Prolog rules work together to figure out the conversational pattern, and how the agent should respond.

Finally, the agent supports the user with visually appealing and informative interfaces throughout the conversation. At each point in the conversation, dynamic web pages help the user keep track of certain filter’s they have requested, although, the agent currently lacks the ability to display available recipes filtered by the user’s requirements. This limitation unfortunately prevents the user from getting a fully comprehensive overview of filtered recipes. MARBEL send information to Javascript and HTML to display any relevant information.

### Conversational Flow
To begin the interaction with the agent, the user must click a start button. This sends a signal to MARBEL that the conversation has started. Our agent, called MealMagnet, will initiate in the c10 pattern, where it greets the user and introduces himself. The user is then expected to greet the agent as well. 

Immediately afterward, the conversation moves into the `a50recipeSelect`, where the user is expected to give the agent a filter. This is also a defined pattern called `a21featureRequest`, which can only be active if the `a50recipeSelect` pattern is at the top level. Once the agent has recognized the user's intent as a `disconfirmation`, the `a21noMoreFilters` pattern activates to indicate that the user does not wish to add any more filters. Depending on if the number of filtered recipes is less than or greater than 15 the user will be redirected to the filtered recipes, or told that there are too many recipes left and is asked to remove filters.

Once the user has selected a recipe, with the intent `recipeConfirm`, it should bring the user to a recipe confirmation page where they can either confirm or deny their chosen recipe. This page however, is not fully functional.

The agent at the end then says farewell to the user, using the `c43` pattern and the user may choose to restart by saying so to the agent. This brings the user back to the recipe overview page where they may start over and start filtering the features that they want. This feature is not complete and can be buggy.

Error handling is also implemented in order to try and mitigate any disruptions from a clean conversation. The `b12` and `b13` patterns are meant to identify when the intent of a user is does not match the currently active pattern, for example if the user tried to thank the agent when they were supposed to add a requirement to the recipes. This is done with helper predicates to identify the user's intent, in order for the agent to respond by repeating the user's intent back to them, then requesting that they say something appropriate for the pattern. The `b12` intent is meant for whenever an intent could not be recognized and the user is just asked to rephrase. These are the intended functionalities of the error handling capabilities, albeit their accuracy is spotty and they can be buggy in conversation, causing the agent to sometimes stop working.

### Examples
Segments of example conversations have already been mentioned, but not from start to finish. One example conversation which the user can try that will work is the following:
1. The user presses the start button and waits for the agent to finish introducing itself. The user should saying a greeting back.
2. Once the agent finishes asking the user what recipe they would like, the user can ask for the agent to recommend something.
3. This will cause the agent to go to the recipe confirmation page where the recipe should be displayed, however is not due to the previously mentioned limitation.

Another example dialog exploring the capabilities of the agent is to ask for filters:
1. The conversation starts out the same as before with the start button and greeting from both the agent and user.
2. This time, the user should as for a filter, such as a North African or Hungarian dish, or for a recipe with cheese and noodles.
3. The webpage will display the number of recipes left after filtering, along with the filters requested by the user.
4. From here on the user can say no to proceed, and the agent will either allow it by saying "Here are the following recipes with your filters" or deny it because there are too many recipes left, and ask the user to add more filters.

## 3. Intent and Slot classifier
In task oriented agents such as Meal Magnet, an intent classifier along with slot classifier works together to parse user input to identify the user’s aim and extract necessary information from the input to fulfil the user's request. Specifically, the intent classifier helps the agent understand the goal of the user and the slot classifier extracts key pieces of information from the input. For our agent, the intent classifier was used to identify the user’s request such as adding a filter(addFilter) when searching for a recipe and the slot classifier was used to extract specific details(mealType) from the user input to narrow the search. So if a user says “Find me a Japanese recipe for lunch”, the agent will infer that the user would like a lunch dish from a Japanese cuisine as seen in Figure 1. The intent and slot classifier ensure that the user input is processed accurately so that a more relevant output can be provided to improve user satisfaction and overall user experience. 

<blockquote>
Inference Results: addFilter 0.9969256520271301 {'cuisine': 'japanese', 'mealType': 'lunch.'}
</blockquote>
Fig 1: Intent and Slot prediction from the given text.

### Dataset Distribution
The dataset provided for use was already split into train and test dataset. The intent distribution training split (Figure 2) shows that the intent addFilter was the most common intent with 2474 instances followed by deleteFilterValue which had 564 instances. Other intents in the dataset had few instances (less than 500) showing that the training data was a bit imbalanced and is more likely to detect addFilter intent along while struggling to recognize rare intents. The slot distribution in training set (Figure 2) also shows a similar trend that ingredient is the most common slot with 828 instances followed by cuisine with 639 instances being one of the most frequently occurring slots while slots like fliterType are underrepresented. The test set (Figure 3) however is more evenly distributed for intents (addFilter is still dominant), however, slots like cuisine and filterType have less instances when compared to train set all of which could lead to variation in performance where it might struggle with rare intents and slots.

<img src="readme_assets/output.png" alt="Training Intent distribution" width='300'/>
<img src="readme_assets/output-3.png" alt="Training Slot distribution" width='300' height="160"/>
<br>
Fig 2: Intent and Slot distribution for train data.

<br>

<img src="readme_assets/output-2.png" alt="Test Intent distribution" width='300'/>
<img src="readme_assets/output-4.png" alt="Test Slot distribution" width='300' height="160"/>
<br>
Fig 3: Intent and Slot distribution for test data.


### Model Evaluation and results
Throughout the process of developing the NLU model, we went through multiple iterations of the model. Each iteration of the model was trained and evaluated to see how it compared to the expected thresholds (Appendix 2). The configurations evaluated were:
Model 1: The Base model with default configurations(Learning rate=5e-5, num_epoch=2, batch_size=16, optimizer=Adam)
Model 2:  Here everything was the same as above but the number of epochs were changed from 2 to 4.
Model 3: Here the only things changed were the optimiser and the number of epochs. AdamW instead of Adam was used for Optimiser and 4 instead of 2 epochs were used along with a dropout layer of 0.1 to the default 0.1 used in BERT. 
Model 4:Here everything was the same as above but the number of epochs were changed from 2 to 5. 
Each model was evaluated based on Accuracy(overall correctness of the model’s prediction), Precision(how many predictions were correct), Recall (how well the model correctly identifies the true intent), and F1 score(provide a measure of accuracy by combining precision and recall). The F1 scores (Micro, Macro, Weighted) were used as the primary evaluator as it provides a balanced measurement, especially for dealing with class imbalances in intent and slot classification to provide overall performance of the model. The table below shows how each model performed on these metrics.

| Model| Intent: Accuracy| Intent: Macro F1 | Intent: Weighted F1 | Slot: Accuracy | Slot: F1 score | Merged slot: Micro F1 | Merged slot: Macro F1 | Merged slot: Weighted F1 |
|-----|------|-----|-----|-----|------|-------|--------|-------|
| Model 1 | 0.9198 | 0.89 | 0.92 | 0.9834 | 0.9828 | 0.87 | 0.83 | 0.85 |
| Model 2 | 0.9198 | 0.89 | 0.92 | 0.9873 | 0.9872 | 0.89 | 0.88 | 0.89 |
| Model 3 | 0.9408 | 0.92 | 0.94 | 0.9886 | 0.9886 | 0.9 | 0.89 | 0.91 |
| Model 4 | 0.9305 | 0.9 | 0.93 | 0.9888 | 0.9888 | 0.9 | 0.89 | 0.91 |

Table 1: Model Configuration results.

Appendix 3a-3d contains all the evaluation reports. Table 1 shows the evaluation results of the models. Based on the results, we see that Model 3 and Model 4 are the best performing ones while Model 1 and Model 2 have a similar performance but not on par with the other two. Model 3 had the best intent accuracy score of 0.9408 (98%) and Model 4 had the highest slot F1-score of 0.9888(98%) which was 0.2 better than Model 3. All the models were able to match if not surpass the thresholds that were defined for instance the recall for slot B-Cuisine was 0.90 in the thresholds but all the models were over the number (0.91, 0.93, 0.96, 0.94) while having difficulties with certain instances like I-filterType (0.0, 0.25, 0.56, 0.58). Intent accuracy had a threshold of 0.89 but the models were able to surpass this value but Model 3 had the best performance with a score of 0.9408 (94%), better than Model 4 which had a the score of 0.9305 (93%) and Model 1 and Model 2, both with a score of 0.9198 (92%). Model 3 also had a better balance between precision and recall which is seen by the Macro and Weighted F1 scores of 0.92 and 0.94 respectively making model 3 better suited for Intent classification. The slot accuracy had a threshold of 0.98 but the models had a slight improvement than the threshold where Model 4 got the score of 0.9888(99%) which was slightly better than Model 3 0.9886. Overall, Model 3 was the superior model since it provides a better balance between intent and slot classification as having a better intent classification score is more detrimental to users as getting this wrong could be erroneous for the whole interaction. 

While developing the models, certain thresholds for intents and slots  like confirmation, fallback, I-cuisine were hard to meet as they were not being recognised which led to a lower scores across metrics as they were perhaps edge cases that were not being recognised or not correctly classified due to under-representation in the datasets. Increasing the number of epochs and changing the Adam optimiser, along with adding a dropout rate did seem to improve the scores as seen in Model 3 and one reason for this could be that the AdamW optimizer ensure proper weight decay which leads to less overfitting and better generalization than Adam. Along with that as the number of epochs were increased from 2 to 5, the chances of underfitting were reduced as the model was able to make multiple passes through the training data so that it could learn complex relations that it was not able to detect which lead to lower scores across metrics in the base model.

To improve the model further there are quite a few things we would like to try. Firstly, adding a validation set could be more useful to generalize well and prevent overfitting even further. Secondly, expanding the dataset by using data augmentation techniques like generating examples which contain more rare intents and slots (e.g. I-cuisine, I-filterType, NoMoreFiltersm, etc) would be beneficial to deal with intents and slots that were underrepresented so that the model can deal with a variety of inputs and lead to a more balanced dataset to further improve the model’s robustness. Thirdly, experimenting with hyperparameter tuning by changing the number of epochs and controlling the learning rate to optimize training. To make this process efficient, using Optuna might be a good option to identify the most impactful hyperparameter. We tried to implement it during the project but due to computing and time restraints (it took 4 hours for a single trial) we chose to not proceed with it. Finally, adding a layer for conditional random field (CRF) layer for slot tagging can help to improve BIO slot classification metrics, especially when dealing with I - labels. 


## 4. Exclusion and the Mechanism

Our exclusion mechanism allows the users of our agent to filter the recipes from the database by preventing the presence of certain ingredients, ingredient types, dietary restrictions, or cuisines. Based on a given user input, the agent is able to understand and adapt to the preferences of the user, thus making the overall experience more personalized for the user. We implemented exclusion within the addFilter intent in Dialogflow. 

Firstly, various training phrases were fed to the agent with a mix of included and excluded items. For instance, a user might ask for “Hungarian dishes with peas but without butter.” The agent has to be able to understand that the desired cuisine is Hungarian, the desired ingredient is ‘peas’ and the undesired one is ‘butter’. Then these values have to be sent within MARBEL for filtering the recipe database and showing desired recipes for the user. We have also integrated 4 excluded parameters and 4 included parameters within the addFilter intent: `@ingredient`, `@cuisine`, `@ingredientType`, `@dietaryRestriction` (excluded or included).

Dialogflow was used for intent recognition and parameter handling. MARBEL and Prolog were applied for implementing exclusion logic in the knowledge base and retrieving the desired recipes for the user, while also handling the Dialogflow parameters. Besides that, the `deleteParameter` and `deleteFilterValue` intents in our agent allow users to remove filters or specific filter values for a personalized experience:

 `deleteParameter` is used to remove entire filter categories, such as cuisines, dietary restrictions, or preparation time, based on inputs like “Forget about the preparation time filter.” We created a `filterType` parameter where we encapsulated these types of filters. It was mapped to entities (`@cuisine`, `@dietaryRestriction`, etc.), and MARBEL and Prolog ensure the updated query reflects these changes. 

 <img src="readme_assets/deleteParameter.png" alt="Action and Parameters for deleteParameter" width="300" />

 `deleteFilterValue` removes specific filter values, such as specific ingredients or cuisines, based on inputs like “Actually, no tofu.” Entities like `@ingredient` and `@cuisine` identify the value for removal. MARBEL updates the filtering logic, ensuring the database query aligns with user preferences.

<img src="readme_assets/deleteFilterValue.png" alt="Action and Parameters for deleteFilterValue" width="300" />

##  5. Extensions

To improve our agent and customize it even more for the users, we have extended our pipeline by adding 2 additional capabilities. One of them is given by the possibility of filtering recipes by “mealType”. Our “mealType” entity includes values such as meals of the day (“breakfast”, “lunch”, “dinner”, etc.), types of recipes (“beverage”, “dessert”, “snack”, “appetizer”, “meal-prep”, etc.), and many others. The entity was connected to the “addFilter” intent in Dialogflow and consequently heavily trained to ensure a big variety of user expressions. Then, the extension was taken care of through MARBEL. Similarly to applying other filters, a Prolog rule added a filter where the recipes must have "mealType" facts in them that match the user's request.

<img src="readme_assets/mealType.png" alt="Meal Type Filtering Extension" width="300" />

Another feature that we have developed is being able to sort recipes that are easy to make. In a world where convenience becomes more and more important to everyone around the world, we agreed that this extension would be highly useful. We created an entity called “easyKeyWord” which was populated with a variety of entries, such as: “easy”, “short time”, “few ingredients”, “low effort”, to name a few. This entity has then been connected to the “addFilter” intent in Dialogflow and was trained similarly to “mealType”. In MARBEL, this slightly different from applying other filters because when the easyKeyWord was recognized, a Prolog rule was set up to check whether the recipe took less than 45 minutes, had less than 15 ingredients and 18 steps.

    easyRecipe(RecipeID) :-
	    time(RecipeID, Time),
	    Time =< 45,
	    findall(Step, step(RecipeID, Step, _), Steps),
        length(Steps, StepCount),
	    StepCount < 18,
	    findall(Ingredient, ingredient(RecipeID, Ingredient), Ingredients),
	    length(Ingredients, IngredientCount),
	    IngredientCount < 15.

    applyFilter('easyKeyword', _, RecipeIDsIn, RecipeIDsOut) :-
	findall(RecipeID, (member(RecipeID, RecipeIDsIn), easyRecipe(RecipeID)), RecipeIDsOut).


<img src="readme_assets/easyKeyword.png" alt="Easy Keyword Filtering Extension" width="300" />



## 6.Pilot User Study 

### 6.1 Set up

To evaluate the usability and effectiveness of the Meal Magnet conversational agent, we conducted a pilot user study using Google Forms. Participants interacted with the agent and provided feedback on some of the aspects of their experience. The goal of this study was to assess the overall user satisfaction, the accuracy of recipe recommendations, engagement levels, and the agent’s ability to understand user inputs. The questionnaire included both quantitative (Likert scale ratings) and qualitative (open-ended feedback) questions. This preliminary evaluation helped us identify strengths and areas for improvement in the agent’s design.

### 6.2 Results

The study gathered multiple responses, which revealed mixed but generally positive feedback. On average, user satisfaction was rated 3.8 out of 5, indicating that most users had a satisfactory experience. The accuracy of recipe recommendations was rated 3 out of 5, suggesting that the agent was somewhat effective at matching user preferences but not consistently. Engagement levels were relatively higher, with users rating the conversation at 4 out of 5, indicating that the interaction was perceived as engaging and natural.
In terms of input understanding, the agent performed well, with users rating it 4 out of 5 for accurately interpreting their queries. However, the agent’s ability to suggest a recipe in a timely manner received mixed feedback. Some users noted that it responded quickly when asked for random recipe suggestions, but when specific criteria were provided, it struggled to deliver results efficiently.
Qualitative feedback has shown additional concerns of some users. They reported that the agent lacked patience—if they took too long to respond, it would not wait, disrupting the flow of conversation. Others noted that when they asked for specific types of recipes, the system did not always return relevant results. While the basic framework of the agent functioned, these responses pointed to several areas where we should focus moving on.

<img src="readme_assets/pilotstudyresults.png" alt="Results of the survey" width="500"/>

### 6.3 Analysis

The main area we need to improve is recipe matching. While the agent performed moderately well, its ability to provide precise recommendations based on user input needs refinement. Making adjustments to the query processing and filtering mechanisms could help ensure that users receive better suggestions.
Another aspect that requires attention is improving flexibility in conversation. Some participants found the agent too rigid, particularly when they took time to think before responding. 
Additionally, while the agent was efficient at providing random recipes, it struggled when users specified detailed criteria. Improving the recommendation algorithm and streamlining data retrieval processes could enhance its responsiveness in these scenarios.
Finally, the pilot study showed us the need for better user guidance and feedback loops. Some users mentioned that the system did not always provide confirmation when it processed their input. Introducing real-time feedback or follow-up questions could help ensure that users feel understood and engaged throughout the interaction.
Overall, the pilot study provided valuable insights into both the strengths and weaknesses of the Meal Magnet agent. We decided to take the feedback into consideration when improving the agent before submitting it, hopefully upgrading Meal Magnet.

### 7 Conclusion

In conclusion, the development of MealMagnet has resulted in a conversational agent that provides a structured and interactive approach to recipe selection. While the system successfully incorporates user preferences and dynamically updates recipe suggestions, there are still areas for improvement in terms of flexibility and response accuracy. The platform offers a foundation for an engaging and adaptive user experience, but further refinements are needed to enhance its overall performance and usability.

A key strength of MealMagnet is its ability to process and refine user inputs through an evolving filtering system that adapts to real-time interactions. The system can recognize spoken requests, extract relevant parameters, and adjust recommendations accordingly. However, its ability to handle more complex or nuanced user preferences remains limited, highlighting the need for a more advanced and responsive filtering mechanism. By integrating a structured Prolog knowledge base with a real-time dialogue agent, the project takes a step toward personalized recipe recommendations, though there is room for better alignment with user expectations.

User feedback from pilot testing revealed that while the system was engaging and relatively easy to interact with, certain limitations affected the overall experience. Challenges such as occasional misinterpretations of input, rigid filtering logic, and delayed responses were noted. Addressing these issues through improved natural language processing (NLP) techniques and more adaptive filtering mechanisms will be crucial for enhancing the system’s reliability and efficiency.

From a technical perspective, the intent and slot classification model delivered promising results, with Model 3 performing better than alternatives in accuracy and adaptability. However, further improvements in training data diversity and model fine-tuning are needed to better accommodate different user inputs. Additionally, optimizing the recipe recommendation algorithm to weigh and prioritize multiple filtering criteria more effectively will improve the relevance of suggestions, ensuring a more tailored and accurate user experience.

Overall, MealMagnet demonstrates the potential of conversational AI in assisting with structured decision making, but it is not without its shortcomings. While it provides a useful framework for recipe exploration, additional refinements in its recommendation logic, user adaptability, and system responsiveness are necessary for it to become a truly seamless and reliable tool. With continued improvements, MealMagnet can evolve into a more intuitive and effective assistant, making meal planning more accessible and engaging.

## Appendix

### Appendix 1 Distribution of Intents and Slots
<img src="readme_assets/intent-distribution" alt="Intent distribution" width="500"/>
<img src="readme_assets/slot-distribution" alt="Slot distribution" width="500"/>

### Appendix 2 Evaluation threshold
<img src="readme_assets/threshold-intent.png" alt="Threshold Intent" width="500"/>
<img src="readme_assets/threshold-bio-slot.png" alt="Threshold Bio slot" width="500"/>
<img src="readme_assets/threshold-merged.png" alt="Threshold Merged" width="500"/>

### Appendix 3 Evaluation reports
- Appendix 3a
<br>
<img src="readme_assets/model-1.png" alt="Base model" width="500"/>

<br>

- Appendix 3b
<br>
<img src="readme_assets/model-2.png" alt="Model with Epoch = 4" width="500"/>

<br>

- Appendix 3c
<br>
<img src="readme_assets/model-3.png" alt="Chosen model with AdamW and dropout and epoch=4" width="500"/>

- Appendix 3d
<br>
<img src="readme_assets/model-4.png" alt="Model with Epoch = 5" width="500"/>

