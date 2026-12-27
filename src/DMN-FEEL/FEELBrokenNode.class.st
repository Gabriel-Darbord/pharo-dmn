"
I stand for a text that FEEL cannot read. A model may hold one such text and still be of use, so my value is null, and the run tells the reason.

	(FEELBrokenNode source: '1 +' reason: 'The expression ends too early') valueIn: (FEELScope run: FEELRun new)

Instance Variables
	reason: a String
"
Class {
	#name : 'FEELBrokenNode',
	#superclass : 'FEELNode',
	#instVars : [
		'reason'
	],
	#category : 'DMN-FEEL-Nodes',
	#package : 'DMN-FEEL',
	#tag : 'Nodes'
}

{ #category : 'instance creation' }
FEELBrokenNode class >> source: aString reason: anotherString [

	^ self new
		  setSource: aString from: 1 to: aString size;
		  setReason: anotherString
]

{ #category : 'analysis' }
FEELBrokenNode >> addConstantsTo: anAxis [

	^ false
]

{ #category : 'evaluating' }
FEELBrokenNode >> does: anInput matchIn: aFEELScope [
	"I can stand for a cell of a table too. Such a cell has no answer."

	self valueIn: aFEELScope.
	^ nil
]

{ #category : 'evaluating' }
FEELBrokenNode >> evaluateIn: aFEELScope [

	^ FEELFailure signal: reason
]

{ #category : 'testing' }
FEELBrokenNode >> isAny [

	^ false
]

{ #category : 'testing' }
FEELBrokenNode >> isBroken [

	^ true
]

{ #category : 'testing' }
FEELBrokenNode >> isNegated [

	^ false
]

{ #category : 'accessing' }
FEELBrokenNode >> reason [

	^ reason
]

{ #category : 'initialization' }
FEELBrokenNode >> setReason: aString [

	reason := aString
]
