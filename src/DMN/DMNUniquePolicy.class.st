"
I am the policy UNIQUE: at most one rule may match.
"
Class {
	#name : 'DMNUniquePolicy',
	#superclass : 'DMNHitPolicy',
	#category : 'DMN-Tables',
	#package : 'DMN',
	#tag : 'Tables'
}

{ #category : 'accessing' }
DMNUniquePolicy class >> letter [

	^ 'U'
]

{ #category : 'accessing' }
DMNUniquePolicy class >> policyName [

	^ 'UNIQUE'
]

{ #category : 'analysis' }
DMNUniquePolicy >> conflictBetween: aDMNRule and: anotherDMNRule [

	^ true
]

{ #category : 'evaluating' }
DMNUniquePolicy >> valueOf: someMatches in: aFEELScope [

	someMatches size > 1 ifTrue: [
			FEELFailure signal:
				(String streamContents: [ :stream | stream << 'Only one rule may match, but ' << (self list: someMatches) << ' do' ]) ].
	^ self select: someMatches first
]
