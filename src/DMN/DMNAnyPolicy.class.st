"
I am the policy ANY: many rules may match when they all give the same result.
"
Class {
	#name : 'DMNAnyPolicy',
	#superclass : 'DMNHitPolicy',
	#category : 'DMN-Tables',
	#package : 'DMN',
	#tag : 'Tables'
}

{ #category : 'accessing' }
DMNAnyPolicy class >> letter [

	^ 'A'
]

{ #category : 'accessing' }
DMNAnyPolicy class >> policyName [

	^ 'ANY'
]

{ #category : 'analysis' }
DMNAnyPolicy >> conflictBetween: aDMNRule and: anotherDMNRule [
	"Both may match when they give the same."

	^ (aDMNRule givesSameAs: anotherDMNRule) ifNotNil: [ :isSame | isSame not ]
]

{ #category : 'evaluating' }
DMNAnyPolicy >> valueOf: someMatches in: aFEELScope [

	| value |
	value := someMatches first value.
	(someMatches allSatisfy: [ :each | FEELType is: each value sameAs: value ]) ifFalse: [
			FEELFailure signal: (String streamContents: [ :stream |
					 stream << 'The rules must give the same result, but ' << (self list: someMatches) << ' do not' ]) ].
	someMatches do: [ :each | each select ].
	^ value
]
