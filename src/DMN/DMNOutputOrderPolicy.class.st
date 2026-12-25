"
I am the policy OUTPUT ORDER: all rules that match give a list, in the order of the values of the output.
"
Class {
	#name : 'DMNOutputOrderPolicy',
	#superclass : 'DMNPriorityPolicy',
	#category : 'DMN-Tables',
	#package : 'DMN',
	#tag : 'Tables'
}

{ #category : 'accessing' }
DMNOutputOrderPolicy class >> letter [

	^ 'O'
]

{ #category : 'accessing' }
DMNOutputOrderPolicy class >> policyName [

	^ 'OUTPUT ORDER'
]

{ #category : 'testing' }
DMNOutputOrderPolicy >> isMultiple [

	^ true
]

{ #category : 'accessing' }
DMNOutputOrderPolicy >> typeOf: aFEELType [

	^ FEELType listOf: aFEELType
]

{ #category : 'evaluating' }
DMNOutputOrderPolicy >> valueOf: someMatches in: aFEELScope [

	^ (self ranked: someMatches) collect: [ :each | self select: each ]
]
