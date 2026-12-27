"
I compare the values of random expressions with those of another engine, Apache KIE. The folder judge/ of the repository holds its side.

	(DMNJudge new)
		makeExpressions: 5000 seed: 1;
		runOther: 'java -cp ... Judge';
		differences

Instance Variables
	expressions: an Array of texts of FEEL
	mine, others: for each expression a text of its value, the same for the same value
"
Class {
	#name : 'DMNJudge',
	#superclass : 'Object',
	#instVars : [
		'expressions',
		'mine',
		'others',
		'parts'
	],
	#category : 'DMN-Tests-Judge',
	#package : 'DMN-Tests',
	#tag : 'Judge'
}

{ #category : 'accessing' }
DMNJudge >> differences [
	"Answer a DMNJudgeDifference for each expression that has another value in the other engine, though all the expressions inside of it have the same one."

	| all |
	all := OrderedDictionary new.
	expressions withIndexDo: [ :each :index |
			| difference |
			difference := DMNJudgeDifference new
				              setExpression: each mine: (mine at: index) other: (others at: index);
				              yourself.
			difference isReal ifTrue: [ all at: each put: difference ] ].
	^ (all reject: [ :each | (parts at: each expression) anySatisfy: [ :part | all includesKey: part ] ]) values asArray
]

{ #category : 'running' }
DMNJudge >> evaluate [
	"Take the values of this library as it is now."

	mine := expressions collect: [ :each | self valueOf: each ]
]

{ #category : 'accessing' }
DMNJudge >> expressions [

	^ expressions
]

{ #category : 'running' }
DMNJudge >> makeExpressions: anInteger seed: anotherInteger [
	"Judge the expressions, and each expression inside of them that needs no variable."

	| maker |
	maker := FEELExpressionMaker seed: anotherInteger.
	anInteger timesRepeat: [ maker next ].
	parts := maker parts.
	expressions := parts keys asArray.
	self evaluate
]

{ #category : 'accessing' }
DMNJudge >> mine [
	"Answer the texts of the values here, one for each expression."

	^ mine
]

{ #category : 'accessing' }
DMNJudge >> numberOfValues [

	^ others size
]

{ #category : 'running' }
DMNJudge >> readOthers: someTexts [
	"Take the values of the other engine, one for each expression."

	someTexts size = expressions size ifFalse: [
			self error: ('The other engine gave {1} values for {2} expressions' format: {
						 someTexts size.
						 expressions size }) ].
	others := someTexts
]

{ #category : 'running' }
DMNJudge >> runOther: aCommand [
	"Run the other engine. The command gets two names of files: that of the expressions, and that of the values it writes."

	| input output |
	input := FileReference newTempFilePrefix: 'feel' suffix: '.txt'.
	output := FileReference newTempFilePrefix: 'values' suffix: '.txt'.
	[
		input writeStreamDo: [ :stream | expressions do: [ :each | stream << each << String lf ] ].
		LibC runCommand: ('{1} "{2}" "{3}"' format: {
					 aCommand.
					 input fullName.
					 output fullName }).
		output exists ifFalse: [ self error: 'The other engine wrote no values' ].
		self readOthers: output contents lines asArray ] ensure: [
			input ensureDelete.
			output ensureDelete ]
]

{ #category : 'comparing' }
DMNJudge >> unexplained [
	"Answer the differences that no DMNJudgeReason fits."

	^ self differences select: [ :each | each reason isNil ]
]

{ #category : 'private' }
DMNJudge >> valueOf: aString [

	| value |
	value := [ FEEL evaluate: aString ]
		         on: FEELSyntaxError
		         do: [ ^ '!' ].
	^ String streamContents: [ :stream | value feelType judge: value on: stream ]
]
