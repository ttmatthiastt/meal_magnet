%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Responses when a flag has been set for a button.					%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% responses for NEW dialog agent 		   %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

flagResponse('mic', 'Please press Start first') :- flag('mic'), waitingForEvent('start').
flagResponse('mic', 'I am already listening') :-
	flag('mic'), listening.
% We might have just stopped listening but still waiting for results from intention
% detection; so case above does not apply but we still need user to be patient. Order of
% these rules therefore is also important.
%flagResponse('mic', 'Wait a second') :-
%	flag('mic'), waitingForEvent('IntentDetectionDone'). % WAIT A SECOND BUG
flagResponse('mic', "Please, I'm talking") :-
	flag('mic'), talking.
flagResponse('mic', 'Not available right now') :- flag('mic'), not(waitingForEvent(_)).
% In all other cases, flags generate an 'empty' response.
flagResponse(_, '').



%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Text generator that generates something to say from scripted text and phrases for 	%%%
%%% intents that the agent will generate (use).						%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

/**
 * text(+Intent:atom, -Txt:string)
 *
 * Generates a string expression for an agent intent label.
 *
 * @Intent	Intent label.
 * @Txt		Textual response for agent to perform intent.
**/

/**
 * text(+PatternID:atom, +Intent:atom, -Txt:string)
 *
 * Generates a string expression for an agent intent in the context of an active pattern.
 *
 * @PatternID	A pattern identifier, must be at top level (see generator below).
 * @Intent	Intent label.
 * @Txt		Textual response for agent to perform intent.
**/
:- dynamic text/2, text/3.

% Text generator that takes dialog context into account.
% We use top level dialog context, e.g.:
% - greeting (c10)
% - recipe selection (a50recipeSelect)
% - recipe choice confirmation (a50recipeConfirm)
% - closing (c40)
text_generator(Intent, SelectedText) :-
	currentTopLevel(PatternId),
	findall(Text, text(PatternId, Intent, Text), Texts),
	random_select(SelectedText, Texts, _).

% Text generator that does not take dialog context into account.
text_generator(Intent, SelectedText) :-
	findall(Text, text(Intent, Text), Texts), random_select(SelectedText, Texts, _).


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Scripted text and phrases for ** GENERIC ** intents (sorted on intent name)		%%%
%%% Text is only provided for those intents that the agent will generate (use). 	%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Intent: appreciationReceipt
text(appreciationReceipt, "You're welcome.").
text(appreciationReceipt, "I'm glad I was able to help.").
text(appreciationReceipt, "My pleasure.").


% Intent: contextMismatch(Intent)
text(a50recipeSelect, contextMismatch(Intent), Txt) :-
	recipesFiltered(Recipes), length(Recipes, L), L>0,
	convertIntent(Intent, IntentString),
	string_concat("I'm not sure I got what you said. ", IntentString, Txt1),
	string_concat(Txt1, ", but I was expecting you to add or remove recipe preferences.", Txt).
	
text(a21featureRequest, contextMismatch(Intent), Txt) :-
	recipesFiltered(Recipes), length(Recipes, L), L>0,
	convertIntent(Intent, IntentString),
	string_concat("I'm not sure I got what you said. ", IntentString, Txt1),
	string_concat(Txt1, ", but I was expecting you to add or remove recipe preferences.", Txt).
	
text(a50recipeConfirm, contextMismatch(Intent), Txt) :-
	recipesFiltered(Recipes), length(Recipes, L), L>0,
	convertIntent(Intent, IntentString),
	string_concat("I'm not sure I got what you said. ", IntentString, Txt1),
	string_concat(Txt1, ", but I was expecting you to confirm the selected recipe.", Txt).

text(c10, contextMismatch(Intent), Txt):-
	convertIntent(Intent, IntentString),
	string_concat("I'm not sure I got what you said. ", IntentString, Txt1),
	string_concat(Txt1, ", but I was expecting a greeting.", Txt).

%%% Converting intent to response strings
convertIntent(appreciation, "You were expressing an appreciation").
convertIntent(checkCapability, "You asked what I can do for you").
convertIntent(greeting, "You were saying Hi").
convertIntent(requestRecommendation, "You were asking me to pick a recipe for you").
convertIntent(recipeRequest, "You were asking for a specific recipe").
convertIntent(addFilter, "You wanted to make your recipe selection more precise.").


% Intent: describeCapability
text(describeCapability, "I am a conversational agent designed to help find the best recipe for you.").
text(describeCapability, "I can find recipes for you based off of your wishes").
	

% Intent: farewell
text(farewell, "").
text(farewell, "Ypu're all set! Have fun cooking, bye!").
text(farewell, "Great choice! Enjoy your recipe, and have a wonderful day!").
text(farewell, "Enjoy your meal!").
text(farewell, "Have a delicious day!").
text(farewell, "Farewell!").
text(farewell, "Goodbye!").


% Intent: greeting
text(greeting, "Hello there!").
text(greeting, "Hey there!").
text(greeting, "Hello chef!").
text(greeting, "Good day!").
text(greeting, "Hi!").
text(greeting, "Hello!").


% Intent: paraphraseRequest
text(paraphraseRequest, "I didn't quite catch that, could you rephrase that?").
text(paraphraseRequest, "Hmm, I didn't catch that. Could you clarify?").
text(paraphraseRequest, "I'm not sure I understand. Could you ask me again, differently?").
text(paraphraseRequest, "Can you clarify what you mean?").


% Intent: selfIdentification (for self-identification of the agent)
text(selfIdentification, Txt) :- agentName(Name), string_concat("My name is ", Name , Txt).

% Intent: apologize
text(apologize, "I am sorry to hear that").
text(apologize, "That is unfortunate.").

% Intent: content
text(content, "I'm glad to hear that.").
text(content, "That's great.").
text(content, "Very well.").


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Scripted text and phrases for ** DOMAIN SPECIFIC ** intents (sorted on intent name)	%%%
%%% Text is only provided for those intents that the agent will generate (use). 	%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Intent: ackFilter (acknowledge filters added; there are recipes that satisfy all filters)
text(ackFilter, Txt) :-
	not(recipesFiltered([])),
	getParamsPatternInitiatingIntent(user, addFilter, Params),
	filters_to_text(Params, TxtPart2),
	string_concat("Here are recipes that ", TxtPart2, Txt1),
	string_concat(Txt1, ". Anything else I should add?", Txt).
	
text(ackFilter, Txt) :-
	not(recipesFiltered([])),
	getParamsPatternInitiatingIntent(user, addFilter, Params),
	filters_to_text(Params, TxtPart2),
	string_concat("I've found recipes that ", TxtPart2, Txt1),
	string_concat(Txt1, ". Would you like to refine your search further?", Txt).
	
text(ackFilter, Txt) :-
	not(recipesFiltered([])),
	getParamsPatternInitiatingIntent(user, addFilter, Params),
	filters_to_text(Params, TxtPart2),
	string_concat("Recipes matching ", TxtPart2, Txt1),
	string_concat(Txt1, " are ready for you. Want to add more preferences?", Txt).

% Intent: featureInquiry
text(featureInquiry, "What kind of recipe would you like?") :- recipesFiltered(Recipes), length(Recipes, L), L>800.
text(featureInquiry, "What other preferences would you like to add?") :- recipesFiltered(Recipes), length(Recipes, L), L<800, L>15, not(memoryKeyValue('show','true')).
text(featureInquiry, "There are no recipes left, please remove more filters") :- recipesFiltered(Recipes), length(Recipes, L), L=0.
text(featureInquiry, "Here are the recipes that fit your requests.") :- (recipesFiltered(Recipes), length(Recipes, L), L>0, L<16) ; memoryKeyValue('show','true').

% Intent: featureRemovalRequest
text(featureRemovalRequest, "Can you have a look again and remove one of your recipe requirements?").
text(featureRemovalRequest, "Try tweaking your filters for more options.").
text(featureRemovalRequest, "Want to broaden your search? PLease reconsider some requirements.").
text(featureRemovalRequest, "Maybe you'd like to adjust the filters for better results?").


% Intent: noRecipesLeft
text(noRecipesLeft, "Hmm, it seems there aren't any recipes that match your filters."):- recipesFiltered([]).
text(noRecipesLeft, "Sorry, no recipes fit those criteria."):- recipesFiltered([]).
text(noRecipesLeft, "Uh-oh, no recipes match those filters."):- recipesFiltered([]).
text(noRecipesLeft, "Your search came up empty."):- recipesFiltered([]).
text(noRecipesLeft, "No luck finding recipes."):- recipesFiltered([]).


% Intent: pictureGranted
text(pictureGranted, "Here are the remaining recipes.").

% Intent: pictureNotGranted
text(pictureNotGranted, "There are still too many recipes, please add more filters").

% Intent: recipeChoiceReceipt (acknowledge user's choice of recipe)
text(recipeChoiceReceipt, Txt) :- currentRecipe(ID), recipeName(ID, Name), string_concat(Name, " sounds delicious!", Txt).


% Intent: recommend (a recipe)
text(recommend, Txt) :- currentRecipe(ID), recipeName(ID, Name), string_concat("What about ", Name, Txt).


% Intent: recipeCheck
text(recipeCheck, Txt) :- 
	currentRecipe(ID), 
	recipeName(ID, Name),
	string_concat("Can you confirm ", Name, Txt1),
	string_concat(Txt1, " is what you would like to cook?", Txt).


% Intent: specifyGoal (asking a user about recipe features they are looking for)
text(specifyGoal, "What recipe would you like to cook?").
text(specifyGoal, "Do you have a specific dish in mind?").
text(specifyGoal, "What kind of recipe are you in the mood for?").


text(clearMemory, ".").
