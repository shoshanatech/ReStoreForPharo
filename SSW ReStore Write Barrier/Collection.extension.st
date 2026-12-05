Extension { #name : 'Collection' }

{ #category : '*SSW ReStore Write Barrier' }
Collection >> isDBImmutable: aBoolean proxy: aDBProxy [
	self isImmutable: aBoolean.

	aDBProxy _collectionSpec targetClass isMutableDirectlyPersistedNonBaseClass ifTrue:
		[self do:
			[ :objOrNil | 
			objOrNil ifNotNil: 
				[ :obj |
				obj 
					isImmutable: aBoolean;
					dbImmutabilityHandler: aDBProxy]]]
]
