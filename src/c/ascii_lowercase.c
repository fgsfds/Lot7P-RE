/* Fold ASCII uppercase values while preserving all other signed inputs. */
int lot7p_ascii_lowercase(int value)
{
    if (value >= 'A' && value <= 'Z')
        value += 'a' - 'A';
    return value;
}
