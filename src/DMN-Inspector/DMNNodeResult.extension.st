Extension { #name : 'DMNNodeResult' }

{ #category : '*DMN-Inspector' }
DMNNodeResult >> graphText [
	"What the graph shows below my name. A function has no value to show."

	^ node isInformation
		  ifTrue: [ self valueText ]
		  ifFalse: [ '' ]
]

{ #category : '*DMN-Inspector' }
DMNNodeResult >> inspectionExplanation: aBuilder [

	<inspectorPresentationOrder: 10 title: 'Why'>
	^ aBuilder newText
		  text: self explanation;
		  beNotEditable;
		  yourself
]

{ #category : '*DMN-Inspector' }
DMNNodeResult >> inspectionRules: aBuilder [

	<inspectorPresentationOrder: 0 title: 'Rules'>
	^ self tables first inspectionRules: aBuilder
]

{ #category : '*DMN-Inspector' }
DMNNodeResult >> inspectionRulesContext: aContext [
	"Most decisions have one table, or none."

	aContext active: self tables isNotEmpty
]

{ #category : '*DMN-Inspector' }
DMNNodeResult >> isPale [
	"The run did not need me."

	^ self hasValue not
]
